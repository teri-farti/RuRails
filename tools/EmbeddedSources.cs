using System;
using System.IO;
using System.Text;
using System.Collections.Generic;

// Reads only string properties; every other binary chunk is preserved verbatim.
public static class EmbeddedSources {
    class Chunk { public string Tag; public byte[] Raw, Data; }
    public class Source {
        public int ClassId, Index; public string ClassName, Name, Text, File;
    }
    static byte[] Decode(byte[] src, int size) {
        var dst = new byte[size]; int i = 0, o = 0;
        while (i < src.Length) {
            int token = src[i++], len = token >> 4;
            if (len == 15) { int b; do { b = src[i++]; len += b; } while (b == 255); }
            Buffer.BlockCopy(src, i, dst, o, len); i += len; o += len;
            if (i == src.Length) break;
            int offset = src[i++] | (src[i++] << 8);
            if (offset == 0 || offset > o) throw new InvalidDataException("Invalid LZ4 offset");
            len = (token & 15) + 4;
            if ((token & 15) == 15) { int b; do { b = src[i++]; len += b; } while (b == 255); }
            for (int k = 0; k < len; k++) { dst[o] = dst[o - offset]; o++; }
        }
        if (o != size) throw new InvalidDataException("LZ4 length mismatch");
        return dst;
    }
    static string Str(BinaryReader r) {
        int length = r.ReadInt32();
        if (length < 0 || length > r.BaseStream.Length - r.BaseStream.Position) throw new InvalidDataException("Invalid string length");
        return Encoding.UTF8.GetString(r.ReadBytes(length));
    }
    static void Str(BinaryWriter w, string value) { var bytes = Encoding.UTF8.GetBytes(value); w.Write(bytes.Length); w.Write(bytes); }
    static List<Chunk> Chunks(byte[] bytes) {
        var chunks = new List<Chunk>();
        using (var r = new BinaryReader(new MemoryStream(bytes))) {
            r.BaseStream.Position = 32;
            while (r.BaseStream.Position < bytes.Length) {
                long start = r.BaseStream.Position;
                string tag = Encoding.ASCII.GetString(r.ReadBytes(4));
                int compressed = r.ReadInt32(), size = r.ReadInt32(); r.ReadInt32();
                var payload = r.ReadBytes(compressed == 0 ? size : compressed);
                if (payload.Length != (compressed == 0 ? size : compressed)) throw new InvalidDataException("Truncated chunk");
                long end = r.BaseStream.Position; var raw = new byte[end - start];
                Buffer.BlockCopy(bytes, (int)start, raw, 0, raw.Length);
                chunks.Add(new Chunk {Tag = tag, Raw = raw, Data = compressed == 0 ? payload : Decode(payload, size)});
            }
        }
        return chunks;
    }
    static Dictionary<int, Tuple<string,int>> Classes(List<Chunk> chunks) {
        var classes = new Dictionary<int, Tuple<string,int>>();
        foreach (var c in chunks) if (c.Tag == "INST") using (var r = new BinaryReader(new MemoryStream(c.Data))) {
            int id = r.ReadInt32(); string cls = Str(r); r.ReadByte(); int count = r.ReadInt32();
            classes[id] = Tuple.Create(cls,count);
        }
        return classes;
    }
    public static List<Source> Read(string model) {
        var chunks = Chunks(System.IO.File.ReadAllBytes(model)); var classes = Classes(chunks);
        var names = new Dictionary<int,string[]>(); var result = new List<Source>();
        foreach (var c in chunks) if (c.Tag == "PROP") using (var r = new BinaryReader(new MemoryStream(c.Data))) {
            int id = r.ReadInt32(); string prop = Str(r); int type = r.ReadByte();
            if (prop != "Name") continue;
            if (type != 1) throw new InvalidDataException("Unsupported Name type");
            var list = new string[classes[id].Item2];
            for (int i = 0; i < list.Length; i++) list[i] = Str(r);
            names[id] = list;
        }
        foreach (var c in chunks) if (c.Tag == "PROP") using (var r = new BinaryReader(new MemoryStream(c.Data))) {
            int id = r.ReadInt32(); string prop = Str(r); int type = r.ReadByte();
            if (prop != "Source") continue;
            if (type != 1) throw new InvalidDataException("Unsupported Source type");
            for (int i = 0; i < classes[id].Item2; i++) result.Add(new Source { ClassId = id, Index = i,
                ClassName = classes[id].Item1, Name = names.ContainsKey(id) ? names[id][i] : classes[id].Item1, Text = Str(r) });
        }
        return result;
    }
    public static bool Update(string model, Source[] sources, string directory) {
        var bytes = System.IO.File.ReadAllBytes(model); var chunks = Chunks(bytes); var classes = Classes(chunks);
        var byKey = new Dictionary<string,Source>();
        foreach (var s in sources) byKey.Add(s.ClassId + ":" + s.Index, s);
        bool changed = false;
        foreach (var c in chunks) if (c.Tag == "PROP") using (var r = new BinaryReader(new MemoryStream(c.Data))) {
            int id = r.ReadInt32(); string prop = Str(r); int type = r.ReadByte();
            if (prop != "Source") continue;
            if (type != 1) throw new InvalidDataException("Unsupported Source type");
            using (var ms = new MemoryStream()) using (var w = new BinaryWriter(ms)) {
                w.Write(id); Str(w, prop); w.Write((byte)type); bool chunkChanged = false;
                for (int i = 0; i < classes[id].Item2; i++) {
                    string original = Str(r), value = original;
                    Source source;
                    if (byKey.TryGetValue(id + ":" + i, out source)) value = System.IO.File.ReadAllText(Path.Combine(directory, source.File));
                    if (value != original) chunkChanged = true;
                    Str(w, value);
                }
                if (chunkChanged) {
                    changed = true; w.Flush(); var payload = ms.ToArray();
                    using (var raw = new MemoryStream()) using (var rw = new BinaryWriter(raw)) {
                        rw.Write(Encoding.ASCII.GetBytes("PROP")); rw.Write(0); rw.Write(payload.Length); rw.Write(0); rw.Write(payload);
                        rw.Flush(); c.Raw = raw.ToArray();
                    }
                }
            }
        }
        if (!changed) return false;
        string temp = model + ".tmp";
        using (var output = System.IO.File.Create(temp)) {
            output.Write(bytes, 0, 32); foreach (var c in chunks) output.Write(c.Raw, 0, c.Raw.Length);
        }
        System.IO.File.Move(temp, model, true);
        return true;
    }
}
