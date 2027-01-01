// SPDX-License-Identifier: GPL-2.0-or-later
// Offline regression tests. The test key and feed live only in this process.
using System;
using System.IO;
using System.IO.Compression;
using System.Text;
using System.Collections.Generic;
using System.Security.Cryptography;
using System.Web.Script.Serialization;

internal static class UpdateTests
{
    static string root;
    static int checks, calls;
    static byte[] zip, sig;
    static string repo, product, key, feed;
    static RSACryptoServiceProvider rsa;
    static readonly UTF8Encoding Utf8 = new UTF8Encoding(false);
    static void Assert(bool ok, string reason)
    {
        if (!ok) throw new Exception(reason);
        checks++;
    }

    static string PathOf(string name) { return Path.Combine(root, name); }
    static string Read(string name) { return File.ReadAllText(PathOf(name)); }
    static void Put(string name, string text)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(PathOf(name)));
        File.WriteAllText(PathOf(name), text, Utf8);
    }
    static string Exe { get { return repo == "wargus" ? "data/stratagus.exe" : "stratagus.exe"; } }
    static string Payload(int version) { return "engine " + version; }
    static string Leaf(int v) { return product + "-Coda-Preview-" + v + "-Windows-x64.zip"; }
    static byte[] Fetch(string url, int limit)
    {
        calls++;
        byte[] raw;
        if (url == "https://api.github.com/repos/CodaLilitari/" + repo + "/releases?per_page=30")
            raw = Utf8.GetBytes(feed);
        else if (url == "https://github.com/CodaLilitari/" + repo + "/releases/download/coda-preview-6/" + Leaf(6)) raw = zip;
        else if (url == "https://github.com/CodaLilitari/" + repo + "/releases/download/coda-preview-6/" + Leaf(6) + ".sig") raw = sig;
        else throw new Exception("Unexpected endpoint " + url);
        Assert(raw.Length <= limit, "download bound");
        return raw;
    }
    static int Run(string mode) { return new Updater(root, key, Fetch).Run(mode); }
    static byte[] Bytes(IDictionary<string, string> data, string extra)
    {
        using (var ms = new MemoryStream()) {
            using (var z = new ZipArchive(ms, ZipArchiveMode.Create, true)) {
                foreach (var pair in data) {
                    using (var w = new StreamWriter(z.CreateEntry(pair.Key).Open(), Utf8)) w.Write(pair.Value);
                }
                if (extra != null) using (var w = z.CreateEntry(extra).Open()) w.WriteByte(88);
            }
            return ms.ToArray();
        }
    }
    static Dictionary<string, string> Files(int v)
    {
        var data = new Dictionary<string, string>();
        data.Add("RELEASE.txt", "CodaPreview/1 " + repo + " " + v + "\n");
        data.Add(Exe, Payload(v));
        data.Add("docs/SDL3.md", "notes " + v);
        data.Add("CodaUpdate.exe", "bootstrap");
        if (repo == "wargus") {
            data.Add("data/scripts/ai/land_attack.lua", "script " + v);
            data.Add("profile/wc2/preferences.lua", "factory");
        }
        var lines = new StringBuilder();
        foreach (var p in data) lines.Append(Updater.Hash(Utf8.GetBytes(p.Value)) + "  " + p.Key + "\n");
        data.Add("MANIFEST.sha256", lines.ToString());
        return data;
    }
    static object Release(int version, bool draft, string digest)
    {
        return new { tag_name = "coda-preview-" + version, draft = draft, prerelease = true, published_at = "2027-01-01T00:00:00Z",
            assets = new [] {
                new { name = Leaf(version), size = zip.Length, state = "uploaded", digest = "sha256:" + digest },
                new { name = Leaf(version) + ".sig", size = sig.Length, state = "uploaded", digest = "sha256:" + Updater.Hash(sig) }
            }};
    }
    static void Feed(string digest = null)
    {
        string d = digest ?? Updater.Hash(zip);
        feed = new JavaScriptSerializer().Serialize(new [] {Release(4,false,d), Release(7,true,d), Release(6,false,d), Release(5,false,d)});
    }
    static void Prepare(string extra = null, int version = 6, bool badManifest = false)
    {
        var data = Files(version);
        if (badManifest) data[Exe] = "wrong";
        zip = Bytes(data, extra);
        sig = rsa.SignData(zip, HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1);
        Feed();
    }
    static void Intact(int version)
    {
        Assert(Read(Exe) == Payload(version) && Read("RELEASE.txt") == Files(version)["RELEASE.txt"], "paired engine and release");
        Assert(Read("docs/SDL3.md") == "notes " + version, "guide matches");
        if (repo == "wargus") Assert(Read("data/scripts/ai/land_attack.lua") == "script " + version, "paired game");
        Assert(Read("profile/wc2/preferences.lua") == "custom" && Read("profile/wc2/save/keep.sav") == "keep" &&
               Read("data/scripts/wc2-config.lua") == "private" && Read("profile/packs/keep") == "hd", "private files");
        Assert(Read("CodaUpdate.exe") == "bootstrap", "running updater");
    }
    static void Cases(string parent, string name)
    {
        product = name;
        repo = product.ToLowerInvariant();
        root = Path.Combine(parent, name + " private copy");
        foreach (var item in Files(5)) Put(item.Key, item.Value);
        Put("profile/wc2/preferences.lua","custom");
        Put("data/scripts/wc2-config.lua","private");
        Put("profile/wc2/save/keep.sav","keep");
        Put("profile/packs/keep","hd");
        Prepare();
        calls = 0;
        Assert(Run("--startup") == 0 && calls == 0 && !Directory.Exists(PathOf(".coda-updates")), "default off");
        Assert(Run("--check") == 0 && calls == 1, "manual check only");
        Intact(5);
        Assert(Run("--enable") == 0 && calls == 1, "enable offline");
        Assert(Run("--startup") == 0 && calls == 4, "automatic update");
        Intact(6);
        Assert(Run("--startup") == 0 && calls == 5, "no reinstall or downgrade");
        Assert(Run("--rollback") == 0, "rollback");
        Intact(5);
        Assert(Run("--startup") == 0 && calls == 5, "rollback turns off automatic updates");
        Feed(new string('0',64));
        Assert(Run("--update") == 1, "reject digest mismatch");
        Intact(5);
        Prepare();
        sig[0] ^= 1;
        Feed();
        Assert(Run("--update") == 1, "reject signature mismatch");
        Intact(5);
        Prepare(null, 5);
        Assert(Run("--update") == 1, "reject re-labelled old archive");
        Prepare(null, 6, true);
        Assert(Run("--update") == 1, "reject broken manifest");
        foreach (string bad in new [] { "../wrong", "data/../../wrong", "RELEASE.txt", "release.TXT", "C:/wrong", "profile/wc2/save/keep.sav" }) {
            Prepare(bad);
            Assert(Run("--update") == 1, "reject unexpected archive entry");
        }
        Intact(5);
        Prepare();
        Put(Exe, "local change");
        Assert(Run("--update") == 1 && Read(Exe) == "local change", "keep modified file");
        Put(Exe, Payload(5));
        using (var busy = File.Open(PathOf(Exe), FileMode.Open, FileAccess.Read, FileShare.None)) {
            Assert(Run("--update") == 1, "in-use game");
        }
        Intact(5);
        var broken = new Updater(root,key,Fetch);
        broken.FailAfterWrite = 1;
        Assert(broken.Run("--update") == 1, "rollback mid-install");
        Intact(5);
        Assert(Run("--update") == 0, "explicit update");
        Intact(6);
        // Simulate loss of power just before the commit marker moved.
        File.Move(PathOf(".coda-updates/previous.zip"), PathOf(".coda-updates/pending.zip"));
        int before = calls;
        Put(Exe, "edited after interruption");
        Assert(Run("--startup") == 2 && Read(Exe) == "edited after interruption" &&
               File.Exists(PathOf(".coda-updates/pending.zip")), "block launch and preserve edits during recovery");
        Put(Exe, Payload(6));
        Assert(Run("--startup") == 0 && calls == before, "recover offline after interruption");
        Intact(5);
        using (File.Open(PathOf(".coda-updates/lock"), FileMode.CreateNew, FileAccess.ReadWrite, FileShare.None)) {
            Assert(Run("--startup") == 2 && calls == before, "block concurrent launch");
        }
        File.Delete(PathOf(".coda-updates/lock"));
        Assert(Run("--enable") == 0, "enable");
        var offline = new Updater(root,key,delegate(string url,int limit) { throw new IOException("offline"); });
        Assert(offline.Run("--startup") == 1, "offline launch allowed");
        Assert(Run("--disable") == 0 && Run("--startup") == 0 && calls == before, "disable");
        Intact(5);
    }
    public static int Main()
    {
        string temp = Path.GetFullPath(Path.GetTempPath());
        string parent = Path.GetFullPath(Path.Combine(temp,"coda-updater-test-"+Guid.NewGuid().ToString("N")));
        if (Directory.Exists(parent) || !parent.StartsWith(temp, StringComparison.OrdinalIgnoreCase)) return 2;
        Directory.CreateDirectory(parent);
        using (rsa = new RSACryptoServiceProvider(3072,new CspParameters(24) { Flags = CspProviderFlags.CreateEphemeralKey })) {
            key = rsa.ToXmlString(false);
            try {
                Cases(parent,"Wargus");
                Cases(parent,"Stratagus");
                Console.WriteLine("PASSED " + checks + " updater assertions");
                return 0;
            } finally {
                if (Directory.Exists(parent)) Directory.Delete(parent, true);
            }
        }
    }
}
