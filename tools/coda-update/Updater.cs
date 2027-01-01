// SPDX-License-Identifier: GPL-2.0-or-later
// Windows portable previews. No service, elevation, shell execution or credentials.
using System;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Net;
using System.Reflection;
using System.Collections.Generic;
using System.Security.Cryptography;
using System.Web.Script.Serialization;
using Files = System.Collections.Generic.SortedDictionary<string, byte[]>;

internal sealed class Updater
{
    const int MiB = 1024 * 1024, MaxArchive = 48 * MiB, MaxExpanded = 128 * MiB;
    const string Manifest = "MANIFEST.sha256", VersionFile = "RELEASE.txt", Goal = "next-manifest.txt";
    const string State = ".coda-updates/", Pending = State + "pending.zip", Previous = State + "previous.zip";
    const string Enabled = State + "enabled";
    static readonly UTF8Encoding Utf8 = new UTF8Encoding(false, true);
    static readonly string[] Engine = {"stratagus.exe", "stratagus-pack.exe", "stratagus-midiplayer.exe"};
    readonly string root, publicKey;
    readonly Func<string,int,byte[]> fetch;
#if UPDATE_TESTS
    internal int FailAfterWrite = -1;
#endif
    internal Updater(string folder, string key, Func<string,int,byte[]> download)
    {
        root = Path.GetFullPath(folder);
        publicKey = key;
        fetch = download;
    }
    internal static string Hash(byte[] data)
    {
        using (var h = SHA256.Create())
            return BitConverter.ToString(h.ComputeHash(data)).Replace("-","").ToLowerInvariant();
    }
    static void Require(bool condition, string why)
    {
        if (!condition) throw new InvalidDataException(why);
    }
    static byte[] Limited(Stream input, int limit)
    {
        using (var data = new MemoryStream()) {
            var buffer = new byte[32768];
            int count;
            while ((count = input.Read(buffer, 0, buffer.Length)) > 0) {
                Require(count <= limit - data.Length, "Size limit exceeded.");
                data.Write(buffer, 0, count);
            }
            return data.ToArray();
        }
    }
    // Only paths listed in the current package's manifest may be changed.
    // Never derive a destination on disk from an unvalidated ZIP entry.
    static void CheckName(string name)
    {
        Require(name.Length <= 190 && Regex.IsMatch(name, @"\A[A-Za-z0-9_+ ./()'-]+\z"), "Invalid package path.");
        foreach (string part in name.Split('/')) {
            Require(part.Length != 0 && part.Trim() == part && !part.EndsWith(".") &&
                !Regex.IsMatch(part, @"\A(CON|AUX|PRN|NUL|COM[0-9]|LPT[0-9])(\.|\z)",RegexOptions.IgnoreCase|RegexOptions.CultureInvariant),
                "Unsupported package path.");
        }
    }
    string Local(string name)
    {
        CheckName(name);
        string current = root;
        foreach (string part in name.Split('/')) {
            current = Path.Combine(current, part);
            try {
                Require((File.GetAttributes(current) & FileAttributes.ReparsePoint) == 0, "Linked update paths are unsupported.");
            } catch (FileNotFoundException) { } catch (DirectoryNotFoundException) { }
        }
        return current;
    }
    static bool Managed(string name)
    {
        if (name == "CodaUpdate.exe" || name == "profile/wc2/preferences.lua" ||
            (!name.Contains("/") && name.EndsWith(".cmd", StringComparison.Ordinal))) return false;
        Require(name != "data/scripts/wc2-config.lua" &&
            (name == Manifest || name == VersionFile || name == "START-HERE.md" || name == "SOURCES.txt" ||
             name == "tools/wartool.exe" || name == "tools/pudconvert.exe" ||
             name == "data/maps/ftm/(2)mushroom-panic.sms" ||
             Engine.Any(e => name == e || name == "data/" + e) ||
             new [] {"data/scripts/", "data/recipes/", "data/shaders/", "licenses/", "docs/"}
                .Any(prefix => name.StartsWith(prefix, StringComparison.Ordinal))), "New layout requires a fresh install.");
        return true;
    }
    static Dictionary<string,string> Index(byte[] manifest)
    {
        var hashes = new Dictionary<string,string>(StringComparer.Ordinal);
        var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase) { Manifest, Goal };
        Require(manifest.Length <= MiB, "Manifest too large.");
        foreach (string line in Utf8.GetString(manifest).Split(new [] {'\n'},StringSplitOptions.RemoveEmptyEntries)) {
            var m = Regex.Match(line, @"\A([a-f0-9]{64})  (.+)\z");
            string name = m.Groups[2].Value;
            Require(m.Success && seen.Add(name), "Invalid or duplicate manifest entry.");
            CheckName(name);
            hashes.Add(name,m.Groups[1].Value);
        }
        Require(hashes.Count < 1000 && hashes.ContainsKey(VersionFile), "Unexpected manifest layout.");
        hashes.Add(Manifest,Hash(manifest));
        return hashes;
    }
    static Files ReadZip(byte[] bytes)
    {
        Require(bytes.Length <= MaxArchive, "Archive too large.");
        var files = new Files(StringComparer.Ordinal);
        var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        int remaining = MaxExpanded;
        using (var z = new ZipArchive(new MemoryStream(bytes),ZipArchiveMode.Read)) {
            Require(z.Entries.Count <= 1001, "Too many entries.");
            foreach (var e in z.Entries) {
                string path = e.FullName;
                CheckName(path);
                Require(seen.Add(path) && e.Length <= remaining, "Invalid archive contents.");
                using (var s = e.Open()) files.Add(path,Limited(s,(int)e.Length));
                Require(files[path].Length == e.Length, "Truncated archive.");
                remaining -= files[path].Length;
            }
        }
        return files;
    }
    static void Validate(Files files, bool backup)
    {
        var hashes = Index(files[Manifest]);
        foreach (var p in hashes) {
            if (backup && !Managed(p.Key)) continue;
            Require(files.ContainsKey(p.Key) && Hash(files[p.Key]) == p.Value, "Package file mismatch.");
        }
        Require(files.Keys.All(k => hashes.ContainsKey(k)), "Unexpected package files.");
        foreach (var k in files.Keys.Where(k => !Managed(k)).ToArray()) files.Remove(k);
    }
    static int Number(byte[] bytes, out string repo)
    {
        var m = Regex.Match(Utf8.GetString(bytes), @"\ACodaPreview/1 (wargus|stratagus) ([1-9][0-9]{0,6})\n\z");
        Require(m.Success,"Use a complete portable preview with this updater.");
        repo = m.Groups[1].Value;
        return Int32.Parse(m.Groups[2].Value);
    }
    Files Installed()
    {
        var hashes = Index(File.ReadAllBytes(Local(Manifest)));
        var files = new Files(StringComparer.Ordinal);
        int remaining = MaxExpanded;
        foreach (string name in hashes.Keys.Where(Managed)) {
            using (var stream = File.OpenRead(Local(name))) files.Add(name,Limited(stream,remaining));
            remaining -= files[name].Length;
            Require(Hash(files[name]) == hashes[name], "Local change detected in " + name + ". Keep that copy and install manually in another folder.");
        }
        return files;
    }

    // Only GitHub's public releases and its HTTPS asset redirects are needed.
    static byte[] Download(string address, int limit)
    {
        Uri uri = new Uri(address);
        var hosts = new [] { "api.github.com", "github.com", "release-assets.githubusercontent.com", "objects.githubusercontent.com" };
        for (int hops = 0; hops <= 3; hops++) {
            Require(uri.Scheme == "https" && uri.IsDefaultPort && uri.UserInfo.Length == 0 &&
                    hosts.Contains(uri.Host), "Unexpected download destination.");
            var r = (HttpWebRequest)WebRequest.Create(uri);
            r.AllowAutoRedirect = false;
            r.UserAgent = "Coda-Portable-Update/1";
            r.Timeout = r.ReadWriteTimeout = 8000;
            using (var res = (HttpWebResponse)r.GetResponse()) {
                if (res.StatusCode == HttpStatusCode.OK) {
                    Require(res.ContentLength <= limit, "Oversized download.");
                    using (var stream = res.GetResponseStream()) return Limited(stream,limit);
                }
                int code = (int)res.StatusCode;
                Require(code == 301 || code == 302 || code == 303 || code == 307 || code == 308, "Download unavailable.");
                uri = new Uri(uri,res.Headers["Location"]);
            }
        }
        throw new IOException("Too many redirects.");
    }
    public sealed class Asset
    {
        public string name { get; set; }
        public long size { get; set; }
        public string digest { get; set; }
        public string state { get; set; }
    }
    public sealed class Release
    {
        public string tag_name { get; set; }
        public bool? draft { get; set; }
        public string published_at { get; set; }
        public Asset[] assets { get; set; }
    }
    byte[] GetAsset(Release release, string path, string name, int limit)
    {
        var entry = release.assets.SingleOrDefault(a => a.name == name && a.state == "uploaded");
        Require(entry != null && entry.size > 0 && entry.size <= limit, "Incomplete release. Try again later.");
        var bytes = fetch(path + name,(int)entry.size);
        Require(bytes.Length == entry.size && entry.digest == "sha256:" + Hash(bytes), "GitHub asset digest mismatch.");
        return bytes;
    }
    internal static void Verify(byte[] data, byte[] sig, string key)
    {
        using (var rsa = new RSACryptoServiceProvider(new CspParameters(24) { Flags = CspProviderFlags.CreateEphemeralKey })) {
            rsa.FromXmlString(key);
            Require(rsa.KeySize == 3072 && sig.Length == 384 &&
                rsa.VerifyData(data,sig,HashAlgorithmName.SHA256,RSASignaturePadding.Pkcs1), "Package signature mismatch.");
        }
    }
    void Latest(bool checkOnly)
    {
        string repo;
        int current = Number(File.ReadAllBytes(Local(VersionFile)),out repo);
        string product = repo == "wargus" ? "Wargus" : "Stratagus";
        var json = fetch("https://api.github.com/repos/CodaLilitari/" + repo + "/releases?per_page=30", 2*MiB);
        var feed = new JavaScriptSerializer().Deserialize<Release[]>(Utf8.GetString(json));
        int best = current;
        Release latest = null;
        foreach (var r in feed) {
            if (r.draft != false || String.IsNullOrEmpty(r.published_at)) continue;
            var m = Regex.Match(r.tag_name ?? "", @"\Acoda-preview-([1-9][0-9]{0,6})\z");
            if (!m.Success || Int32.Parse(m.Groups[1].Value) <= best) continue;
            best = Int32.Parse(m.Groups[1].Value);
            latest = r;
        }
        Console.WriteLine("{0} Preview {1}. {2}", product, current, latest == null ?
            "No newer public preview found." : "Preview " + best + " is available.");
        if (checkOnly || latest == null) return;
        var before = Installed();
        string name = product + "-Coda-Preview-" + best + "-Windows-x64.zip";
        string path = "https://github.com/CodaLilitari/" + repo + "/releases/download/coda-preview-" + best + "/";
        var sig = GetAsset(latest,path,name + ".sig",384);
        var data = GetAsset(latest,path,name,MaxArchive);
        Verify(data,sig,publicKey);
        var after = ReadZip(data);
        Validate(after,false);
        string incoming;
        Require(Number(after[VersionFile],out incoming) == best && incoming == repo, "Wrong package or version.");
        Commit(before,after);
        Console.WriteLine("Installed " + product + " Preview " + best + ".");
    }

    // Snapshot the complete managed set before the first replacement. A pending
    // snapshot survives a lost process. A verified commit promotes it to rollback.
    byte[] Snapshot(Files before, byte[] nextManifest)
    {
        using (var buffer = new MemoryStream()) {
            using (var zip = new ZipArchive(buffer, ZipArchiveMode.Create, true)) {
                foreach (var pair in before)
                    using (var writer = zip.CreateEntry(pair.Key).Open()) writer.Write(pair.Value,0,pair.Value.Length);
                using (var writer = zip.CreateEntry(Goal).Open()) writer.Write(nextManifest,0,nextManifest.Length);
            }
            return buffer.ToArray();
        }
    }
    Files Backup(string path, out Dictionary<string,string> goal)
    {
        var snapshot = ReadZip(File.ReadAllBytes(Local(path)));
        goal = Index(snapshot[Goal]);
        snapshot.Remove(Goal);
        Validate(snapshot,true);
        Require(snapshot.Keys.SequenceEqual(goal.Keys.Where(Managed).OrderBy(k => k,StringComparer.Ordinal)),
            "Restore needs the original install layout.");
        return snapshot;
    }
    string TempName() { return Local(State + Guid.NewGuid().ToString("N") + ".tmp"); }
    static void WriteNew(string name, byte[] data)
    {
        using (var writer = new FileStream(name,FileMode.CreateNew,FileAccess.Write,FileShare.None)) {
            writer.Write(data,0,data.Length);
            writer.Flush(true);
        }
    }
    void Put(string name, byte[] bytes, string expected)
    {
        string temp = TempName(), dest = Local(name);
        try {
            WriteNew(temp,bytes);
            Require(Hash(File.ReadAllBytes(dest)) == expected, "A file changed during update. Close other editors.");
            File.Replace(temp,dest,null);
            Require(Hash(File.ReadAllBytes(dest)) == Hash(bytes), "File replacement failed.");
        } finally {
            if (File.Exists(temp)) File.Delete(temp);
        }
    }
    void Recover()
    {
        Dictionary<string,string> goal;
        var old = Backup(Pending,out goal);
        var changes = new List<string>();
        foreach (var p in old) {
            string now = Hash(File.ReadAllBytes(Local(p.Key)));
            if (now == Hash(p.Value)) continue;
            Require(now == goal[p.Key], "Recovery paused to protect a local edit in " + p.Key + ".");
            changes.Add(p.Key);
        }
        foreach (string path in changes) Put(path,old[path],goal[path]);
        Installed();
        File.Delete(Local(Pending));
        Console.WriteLine("Restored the previous installation.");
    }
    void Commit(Files before, Files after)
    {
        Require(before.Keys.SequenceEqual(after.Keys), "Package layout changed. Please install in a new folder.");
        string temp = TempName(), pending = Local(Pending), previous = Local(Previous);
        var changed = before.Keys.Where(k => !before[k].SequenceEqual(after[k])).ToList();
        // Fail before making any change when the engine or an updated file is in use.
        foreach (var k in before.Keys.Where(k => changed.Contains(k) || k.EndsWith(".exe",StringComparison.Ordinal))) {
            using (File.Open(Local(k),FileMode.Open,FileAccess.ReadWrite,FileShare.None)) {}
        }
        try {
            WriteNew(temp,Snapshot(before,after[Manifest]));
            Dictionary<string,string> goal;
            Backup(State + Path.GetFileName(temp),out goal);
            File.Move(temp,pending);
        } finally {
            if (File.Exists(temp)) File.Delete(temp);
        }
        try {
            foreach (string k in changed) {
                Put(k,after[k],Hash(before[k]));
#if UPDATE_TESTS
                if (--FailAfterWrite == 0) throw new IOException("Simulated interruption");
#endif
            }
            Require(Installed()[Manifest].SequenceEqual(after[Manifest]), "Update did not finish.");
            if (File.Exists(previous)) File.Replace(pending,previous,null);
            else File.Move(pending,previous);
        } catch {
            if (File.Exists(pending)) Recover();
            throw;
        }
    }
    void Rollback()
    {
        Dictionary<string,string> goal;
        var old = Backup(Previous,out goal);
        var now = Installed();
        Require(Hash(now[Manifest]) == goal[Manifest], "This backup belongs to a different installation.");
        File.Delete(Local(Enabled));
        Commit(now,old);
        Console.WriteLine("Restored the previous version. Automatic updates are off.");
    }
    internal int Run(string mode)
    {
        bool safeToLaunch = false;
        try {
            if (mode == "--startup" && !File.Exists(Local(Enabled)) && !File.Exists(Local(Pending)) &&
                !File.Exists(Local(State + "lock"))) return 0;
            Directory.CreateDirectory(Local(".coda-updates"));
            using (var guard = new FileStream(Local(State + "lock"),FileMode.OpenOrCreate,FileAccess.ReadWrite,
                   FileShare.None,4096,FileOptions.DeleteOnClose)) {
                if (File.Exists(Local(Pending))) {
                    Recover();
                    File.Delete(Local(Enabled));
                    Console.WriteLine("Automatic updates are off after recovery. Retry your last action if needed.");
                    return 0;
                }
                safeToLaunch = true;
                switch (mode) {
                    case "--startup":
                        if (File.Exists(Local(Enabled))) Latest(false);
                        break;
                    case "--enable":
                        Installed();
                        if (!File.Exists(Local(Enabled))) WriteNew(Local(Enabled),Utf8.GetBytes("enabled\n"));
                        Console.WriteLine("Automatic preview updates are on for this folder.");
                        break;
                    case "--disable":
                        File.Delete(Local(Enabled));
                        Console.WriteLine("Automatic updates are off.");
                        break;
                    case "--update": Latest(false); break;
                    case "--check": Latest(true); break;
                    case "--rollback": Rollback(); break;
                    default: throw new ArgumentException("Unknown update option.");
                }
            }
            return 0;
        } catch (Exception e) {
            Console.Error.WriteLine("Update stopped. " + e.Message);
            if (safeToLaunch && !File.Exists(Path.Combine(root,Pending))) return 1;
            Console.Error.WriteLine("Close other copies and run the updater again before playing.");
            return 2;
        }
    }
    static int Main(string[] args)
    {
        ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
        string key;
        using (var r = new StreamReader(Assembly.GetExecutingAssembly().GetManifestResourceStream("ReleaseKey.xml")))
            key = r.ReadToEnd().Trim();
        if (args.Length == 2 && args[0] == "--verify") {
            try {
                Verify(File.ReadAllBytes(args[1]), File.ReadAllBytes(args[1] + ".sig"), key);
                Console.WriteLine("Verified release signature.");
                return 0;
            } catch (Exception e) { Console.Error.WriteLine(e.Message); return 1; }
        }
        var u = new Updater(AppDomain.CurrentDomain.BaseDirectory,key,Download);
        if (args.Length == 1) return u.Run(args[0]);
        if (args.Length != 0) return 1;
        try {
            string repo;
            int v = Number(File.ReadAllBytes(u.Local(VersionFile)),out repo);
            Console.WriteLine("{0}  |  Coda Preview {1}",repo == "wargus" ? "Wargus" : "Stratagus",v);
            Console.WriteLine("Automatic updates are " + (File.Exists(u.Local(Enabled)) ? "ON" : "OFF") + " for this folder.");
            Console.WriteLine("When enabled, the launcher contacts GitHub and installs newer signed previews before play.");
            Console.WriteLine("Keep multiplayer peers on the same version. Your game data, settings and saves stay local.\n");
            Console.WriteLine("1   Enable automatic updates\n2   Disable automatic updates\n3   Check without installing");
            Console.WriteLine("4   Install the newest preview once\n5   Restore the previous version and turn updates off\nEnter to quit");
            string choice = Console.ReadLine();
            var options = new [] {"--enable","--disable","--check","--update","--rollback"};
            int i;
            if (!Int32.TryParse(choice,out i) || i < 1 || i > options.Length) return 0;
            int result = u.Run(options[i-1]);
            Console.WriteLine("Press Enter to close.");
            Console.ReadLine();
            return result;
        } catch (Exception e) {
            Console.Error.WriteLine(e.Message);
            Console.WriteLine("Run CodaUpdate.exe --startup to recover an interrupted update. Press Enter to close.");
            Console.ReadLine();
            return 2;
        }
    }
}
