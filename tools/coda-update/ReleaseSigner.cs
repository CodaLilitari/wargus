// SPDX-License-Identifier: GPL-2.0-or-later
// Maintainer tool only. Never distribute the encrypted key or put it in a checkout.
using System;
using System.IO;
using System.Security.Cryptography;

internal static class ReleaseSigner
{
    static readonly byte[] Purpose = System.Text.Encoding.ASCII.GetBytes("Coda portable release signatures v1");
    static void WriteNew(string file, byte[] data)
    {
        using (var s = new FileStream(file, FileMode.CreateNew, FileAccess.Write, FileShare.None)) {
            s.Write(data, 0, data.Length);
            s.Flush(true);
        }
    }
    static int Main(string[] args)
    {
        if (!((args.Length == 3 && args[0] == "new") || (args.Length == 5 && args[0] == "sign"))) {
            Console.Error.WriteLine("ReleaseSigner new PRIVATE.dpapi PUBLIC.xml");
            Console.Error.WriteLine("ReleaseSigner sign PRIVATE.dpapi PUBLIC.xml PACKAGE.zip PACKAGE.zip.sig");
            return 1;
        }
        try {
            using (var rsa = new RSACryptoServiceProvider(3072, new CspParameters(24) { Flags = CspProviderFlags.CreateEphemeralKey })) {
                if (args[0] == "new") {
                    if (File.Exists(args[1]) || File.Exists(args[2])) throw new IOException("Choose unused paths.");
                    var secret = rsa.ExportCspBlob(true);
                    try {
                        WriteNew(args[1], ProtectedData.Protect(secret, Purpose, DataProtectionScope.CurrentUser));
                    } finally { Array.Clear(secret, 0, secret.Length); }
                    WriteNew(args[2], System.Text.Encoding.ASCII.GetBytes(rsa.ToXmlString(false) + "\n"));
                } else {
                    var secret = ProtectedData.Unprotect(File.ReadAllBytes(args[1]), Purpose, DataProtectionScope.CurrentUser);
                    try { rsa.ImportCspBlob(secret); } finally { Array.Clear(secret, 0, secret.Length); }
                    if (rsa.KeySize != 3072 || rsa.ToXmlString(false) != File.ReadAllText(args[2]).Trim())
                        throw new InvalidDataException("Release key mismatch.");
                    using (var input = File.OpenRead(args[3])) {
                        var sig = rsa.SignData(input, HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1);
                        input.Position = 0;
                        if (!rsa.VerifyData(input, sig, HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1))
                            throw new InvalidDataException("Failed to verify signature.");
                        WriteNew(args[4], sig);
                    }
                }
            }
            return 0;
        } catch (Exception e) {
            Console.Error.WriteLine(e.Message);
            return 1;
        }
    }
}
