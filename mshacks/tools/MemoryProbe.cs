using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;

// MemoryProbe - 64-bit read-only memory tool for finding a value in a game client.
// Must run as a 64-bit process (compile with csc /platform:x64).
class MemoryProbe
{
    const uint PROCESS_QUERY_INFORMATION = 0x0400;
    const uint PROCESS_VM_READ = 0x0010;

    [DllImport("kernel32.dll", SetLastError = true)]
    static extern IntPtr OpenProcess(uint access, bool inherit, int pid);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool CloseHandle(IntPtr h);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool ReadProcessMemory(IntPtr h, IntPtr addr, byte[] buf, IntPtr size, out IntPtr read);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern int VirtualQueryEx(IntPtr h, IntPtr addr, out MEMORY_BASIC_INFORMATION mbi, IntPtr len);
    [DllImport("kernel32.dll")]
    static extern bool IsWow64Process(IntPtr h, out bool wow);
    [DllImport("user32.dll")]
    static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")]
    static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")]
    static extern bool PrintWindow(IntPtr h, IntPtr dc, uint flags);
    [DllImport("user32.dll")]
    static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")]
    static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")]
    static extern bool EnumWindows(EnumWindowsProc cb, IntPtr l);
    delegate bool EnumWindowsProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")]
    static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern int GetClassName(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")]
    static extern IntPtr SendMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
    [DllImport("user32.dll")]
    static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll")]
    static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")]
    static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
    [DllImport("user32.dll")]
    static extern uint SendInput(uint n, INPUT[] inputs, int size);
    [DllImport("user32.dll", EntryPoint = "SendInput")]
    static extern uint SendInputMouse(uint n, INPUTM[] inputs, int size);
    [DllImport("user32.dll")]
    static extern uint MapVirtualKey(uint code, uint mapType);
    [StructLayout(LayoutKind.Explicit, Size = 40)]
    struct INPUT
    {
        [FieldOffset(0)] public uint type;
        [FieldOffset(8)] public ushort wVk;
        [FieldOffset(10)] public ushort wScan;
        [FieldOffset(12)] public uint dwFlags;
        [FieldOffset(16)] public uint time;
        [FieldOffset(24)] public IntPtr dwExtraInfo;
    }
    [StructLayout(LayoutKind.Explicit, Size = 40)]
    struct INPUTM
    {
        [FieldOffset(0)] public uint type;
        [FieldOffset(8)] public int dx;
        [FieldOffset(12)] public int dy;
        [FieldOffset(16)] public uint mouseData;
        [FieldOffset(20)] public uint dwFlags;
        [FieldOffset(24)] public uint time;
        [FieldOffset(32)] public IntPtr dwExtraInfo;
    }
    [DllImport("user32.dll")]
    static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
    [DllImport("user32.dll")]
    static extern uint GetWindowThreadProcessId(IntPtr h, IntPtr pid);
    [DllImport("user32.dll")]
    static extern bool AttachThreadInput(uint idAttach, uint idAttachTo, bool fAttach);
    [DllImport("kernel32.dll")]
    static extern uint GetCurrentThreadId();
    [DllImport("user32.dll")]
    static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")]
    static extern void mouse_event(uint flags, uint dx, uint dy, uint data, UIntPtr extra);
    [DllImport("user32.dll")]
    static extern bool GetClientRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")]
    static extern bool ClientToScreen(IntPtr h, ref POINT p);
    [StructLayout(LayoutKind.Sequential)]
    struct RECT { public int Left, Top, Right, Bottom; }
    [StructLayout(LayoutKind.Sequential)]
    struct POINT { public int X, Y; }

    [StructLayout(LayoutKind.Sequential)]
    struct MEMORY_BASIC_INFORMATION
    {
        public IntPtr BaseAddress;
        public IntPtr AllocationBase;
        public uint AllocationProtect;
        public IntPtr RegionSize;
        public uint State;
        public uint Protect;
        public uint Type;
    }

    struct ModuleInfo { public string Name; public ulong Base; public ulong Size; }

    static IntPtr hProc;
    static int pid;

    static int Main(string[] args)
    {
        // Match the game's coordinate space: without this the process is DPI
        // virtualized (client 1536x864 instead of 1920x1080 at 125 %), so every
        // screen coordinate is scaled by 1/1.25 and clicks land off target.
        try { SetProcessDpiAwareness(2); } catch { }
        if (args.Length < 2)
        {
            Usage();
            return 2;
        }
        string cmd = args[0].ToLowerInvariant();
        string proc = args[1];
        // Commands that do not act on the game process.
        if (cmd == "kill")
        {
            string n = proc.ToLowerInvariant();
            if (n.EndsWith(".exe")) n = n.Substring(0, n.Length - 4);
            foreach (var pr in Process.GetProcessesByName(n))
            {
                try
                {
                    if (pr.Id == Process.GetCurrentProcess().Id) continue;
                    pr.Kill(); Console.WriteLine("killed " + pr.Id);
                }
                catch { }
            }
            return 0;
        }
        if (cmd == "copy")
        {
            if (args.Length < 3) { Console.WriteLine("copy <src> <dst>"); return 2; }
            File.Copy(proc, args[2], true);
            Console.WriteLine("copied to " + args[2]);
            return 0;
        }
        if (cmd == "launch")
        {
            Process.Start(new ProcessStartInfo { FileName = proc, UseShellExecute = false });
            Console.WriteLine("launched " + proc);
            return 0;
        }
        var p = FindProcess(proc);
        if (p == null) { Console.WriteLine("process not found: " + proc); return 3; }

        pid = p.Id;
        hProc = OpenProcess(PROCESS_QUERY_INFORMATION | PROCESS_VM_READ, false, pid);
        if (hProc == IntPtr.Zero) { Console.WriteLine("OpenProcess failed: " + Marshal.GetLastWin32Error()); return 4; }

        bool wow;
        IsWow64Process(hProc, out wow);
        Console.WriteLine("pid=" + pid + " wow64=" + wow + " (must be False for a native x64 target)");

        try
        {
            switch (cmd)
            {
                case "modules": CmdModules(); break;
                case "scan":
                    if (args.Length < 4) { Usage(); return 2; }
                    CmdScan(args[2].ToLowerInvariant(), args[3]); break;
                case "next":
                    if (args.Length < 4) { Usage(); return 2; }
                    CmdNext(args[2].ToLowerInvariant(), args[3]); break;
                case "read":
                    if (args.Length < 3) { Usage(); return 2; }
                    CmdRead(args[2]); break;
                case "watch":
                    if (args.Length < 4) { Usage(); return 2; }
                    CmdWatch(args[2], args[3], args.Length > 4 ? int.Parse(args[4]) : 200); break;
                case "scanstr":
                    if (args.Length < 3) { Usage(); return 2; }
                    CmdScanStr(args[2]); break;
                case "scanpair":
                    if (args.Length < 5) { Usage(); return 2; }
                    CmdScanPair(int.Parse(args[2]), int.Parse(args[3]), Convert.ToInt32(args[4], 16)); break;
                case "scanquad":
                    if (args.Length < 4) { Usage(); return 2; }
                    CmdScanQuad(int.Parse(args[2]), int.Parse(args[3])); break;
                case "refsall":
                    if (args.Length < 3) { Usage(); return 2; }
                    CmdRefsAll(args[2]); break;
                case "huntfile":
                    if (args.Length < 7) { Usage(); return 2; }
                    CmdHuntFile(args[2], Convert.ToInt32(args[3], 16), int.Parse(args[4]), int.Parse(args[5]), int.Parse(args[6])); break;
                case "checklist":
                    if (args.Length < 5) { Usage(); return 2; }
                    CmdCheckList(args[2], int.Parse(args[3]), int.Parse(args[4])); break;
                case "scanhex":
                    if (args.Length < 3) { Usage(); return 2; }
                    CmdScanHex(args[2]); break;
                case "showwin":
                    ShowWindow(p.MainWindowHandle, 9);
                    System.Threading.Thread.Sleep(300);
                    SetForegroundWindow(p.MainWindowHandle);
                    Console.WriteLine("hwnd=" + p.MainWindowHandle + " iconic=" + IsIconic(p.MainWindowHandle));
                    break;
                case "windows":
                    EnumWindows((h, l) =>
                    {
                        uint wp; GetWindowThreadProcessId(h, out wp);
                        if (wp != (uint)pid) return true;
                        var cls = new StringBuilder(256); GetClassName(h, cls, 256);
                        var txt = new StringBuilder(256); GetWindowText(h, txt, 256);
                        Console.WriteLine(string.Format("{0:X8} visible={1} iconic={2} class={3} title={4}",
                            h.ToInt64(), IsWindowVisible(h), IsIconic(h), cls.ToString(), txt.ToString()));
                        return true;
                    }, IntPtr.Zero);
                    break;
                case "restore":
                    EnumWindows((h, l) =>
                    {
                        uint wp; GetWindowThreadProcessId(h, out wp);
                        if (wp != (uint)pid || !IsWindowVisible(h)) return true;
                        if (!IsIconic(h)) { Console.WriteLine(h.ToInt64().ToString("X8") + " normal"); return true; }
                        ShowWindow(h, 9);
                        System.Threading.Thread.Sleep(250);
                        if (IsIconic(h)) { ShowWindow(h, 3); System.Threading.Thread.Sleep(250); }
                        if (IsIconic(h)) { SendMessage(h, 0x0112, (IntPtr)0xF120, IntPtr.Zero); System.Threading.Thread.Sleep(250); }
                        if (IsIconic(h)) { SetWindowPos(h, IntPtr.Zero, 40, 40, 1280, 720, 0x0040); System.Threading.Thread.Sleep(250); }
                        Console.WriteLine(h.ToInt64().ToString("X8") + " iconic=" + IsIconic(h));
                        return true;
                    }, IntPtr.Zero);
                    break;
                case "dump":
                    if (args.Length < 4) { Usage(); return 2; }
                    CmdDump(ParseAddr(args[2]), Convert.ToInt32(args[3], 16)); break;
                case "ptrs":
                    if (args.Length < 3) { Usage(); return 2; }
                    CmdPtrs(ParseAddr(args[2]), args.Length > 3 ? int.Parse(args[3]) : 3); break;
                case "diff":
                    if (args.Length < 5) { Usage(); return 2; }
                    CmdDiff(ParseAddr(args[2]), Convert.ToInt32(args[3], 16), int.Parse(args[4])); break;
                case "watchints":
                    if (args.Length < 6) { Usage(); return 2; }
                    CmdWatchInts(ParseAddr(args[2]), int.Parse(args[3]), args[4], int.Parse(args[5])); break;
                case "range":
                    if (args.Length < 5) { Usage(); return 2; }
                    CmdRange(ParseAddr(args[2]), Convert.ToInt32(args[3], 16), int.Parse(args[4])); break;
                case "rangefile":
                    if (args.Length < 5) { Usage(); return 2; }
                    CmdRangeFile(args[2], Convert.ToInt32(args[3], 16), int.Parse(args[4])); break;
                case "walkpair":
                    if (args.Length < 9) { Usage(); return 2; }
                    CmdWalkPair(int.Parse(args[2]), float.Parse(args[3], CultureInfo.InvariantCulture), float.Parse(args[4], CultureInfo.InvariantCulture),
                        float.Parse(args[5], CultureInfo.InvariantCulture), float.Parse(args[6], CultureInfo.InvariantCulture),
                        float.Parse(args[7], CultureInfo.InvariantCulture), float.Parse(args[8], CultureInfo.InvariantCulture)); break;
                case "snapsave":
                    if (args.Length < 7) { Usage(); return 2; }
                    CmdSnapSave(args[2], float.Parse(args[3], CultureInfo.InvariantCulture), float.Parse(args[4], CultureInfo.InvariantCulture),
                        float.Parse(args[5], CultureInfo.InvariantCulture), float.Parse(args[6], CultureInfo.InvariantCulture)); break;
                case "compare":
                    if (args.Length < 9) { Usage(); return 2; }
                    CmdCompare(args[2], float.Parse(args[3], CultureInfo.InvariantCulture), float.Parse(args[4], CultureInfo.InvariantCulture),
                        float.Parse(args[5], CultureInfo.InvariantCulture), float.Parse(args[6], CultureInfo.InvariantCulture),
                        float.Parse(args[7], CultureInfo.InvariantCulture), float.Parse(args[8], CultureInfo.InvariantCulture)); break;
                case "snapint":
                    if (args.Length < 7) { Usage(); return 2; }
                    CmdSnapInt(args[2], int.Parse(args[3]), int.Parse(args[4]), int.Parse(args[5]), int.Parse(args[6])); break;
                case "cmpint":
                    if (args.Length < 9) { Usage(); return 2; }
                    CmdCmpInt(args[2], int.Parse(args[3]), int.Parse(args[4]), int.Parse(args[5]), int.Parse(args[6]), int.Parse(args[7]), int.Parse(args[8])); break;
                case "walk":
                    if (args.Length < 4) { Usage(); return 2; }
                    CmdWalkKey(args[2].ToLowerInvariant(), int.Parse(args[3])); break;
                case "sleep":
                    if (args.Length < 3) { Usage(); return 2; }
                    System.Threading.Thread.Sleep(int.Parse(args[2]));
                    Console.WriteLine("slept " + args[2]);
                    break;
                case "bgwatch":
                    if (args.Length < 6) { Usage(); return 2; }
                    {
                        var self = Process.GetCurrentProcess().MainModule.FileName;
                        var psi = new ProcessStartInfo
                        {
                            FileName = self,
                            Arguments = "watchints " + proc + " " + args[2] + " " + args[3] + " " + args[4] + " " + args[5],
                            UseShellExecute = false,
                            CreateNoWindow = true,
                            RedirectStandardOutput = true,
                            RedirectStandardError = true
                        };
                        Process.Start(psi);
                        Console.WriteLine("bgwatch started");
                    }
                    break;
                case "watchshort":
                    if (args.Length < 5) { Usage(); return 2; }
                    CmdWatchShort(ParseAddr(args[2]), args[3], int.Parse(args[4])); break;
                case "bgshort":
                    if (args.Length < 5) { Usage(); return 2; }
                    {
                        var self = Process.GetCurrentProcess().MainModule.FileName;
                        var psi = new ProcessStartInfo
                        {
                            FileName = self,
                            Arguments = "watchshort " + proc + " " + args[2] + " " + args[3] + " " + args[4],
                            UseShellExecute = false,
                            CreateNoWindow = true,
                            RedirectStandardOutput = true,
                            RedirectStandardError = true
                        };
                        Process.Start(psi);
                        Console.WriteLine("bgshort started");
                    }
                    break;
                case "watchstate":
                    if (args.Length < 6) { Usage(); return 2; }
                    CmdWatchState(args[2], int.Parse(args[3]), ParseAddr(args[4]), ParseAddr(args[5])); break;
                case "bgstate":
                    if (args.Length < 6) { Usage(); return 2; }
                    {
                        var self = Process.GetCurrentProcess().MainModule.FileName;
                        var psi = new ProcessStartInfo
                        {
                            FileName = self,
                            Arguments = "watchstate " + proc + " " + args[2] + " " + args[3] + " " + args[4] + " " + args[5],
                            UseShellExecute = false,
                            CreateNoWindow = true,
                            RedirectStandardOutput = true,
                            RedirectStandardError = true
                        };
                        Process.Start(psi);
                        Console.WriteLine("bgstate started");
                    }
                    break;
                case "clickwin":
                    if (args.Length < 4) { Usage(); return 2; }
                    CmdClickWindow(int.Parse(args[2]), int.Parse(args[3])); break;
                case "shot":
                    if (args.Length < 3) { Usage(); return 2; }
                    CmdShot(args[2]); break;
                case "shotfull":
                    if (args.Length < 3) { Usage(); return 2; }
                    CmdShotFull(args[2]); break;
                case "postclick":
                    if (args.Length < 5) { Usage(); return 2; }
                    CmdPostClick(int.Parse(args[2]), int.Parse(args[3])); break;
                case "click":
                    if (args.Length < 4) { Usage(); return 2; }
                    CmdClick(int.Parse(args[2]), int.Parse(args[3])); break;
                case "raisewin":
                    if (args.Length < 2) { Usage(); return 2; }
                    CmdRaiseWindow(); break;
                case "rect":
                    CmdRect(); break;
                case "movewin":
                    if (args.Length < 4) { Usage(); return 2; }
                    CmdMoveWindow(int.Parse(args[2]), int.Parse(args[3])); break;
                case "follow":
                    if (args.Length < 3) { Usage(); return 2; }
                    CmdFollow(ParseAddr(args[2]), args.Length > 3 ? Convert.ToInt32(args[3], 16) : 0x400); break;
                case "dumpfile":
                    if (args.Length < 4) { Usage(); return 2; }
                    CmdDumpFile(ParseAddr(args[2]), Convert.ToInt32(args[3], 16), args[4]); break;
                case "followfile":
                    if (args.Length < 4) { Usage(); return 2; }
                    CmdFollowFile(ParseAddr(args[2]), Convert.ToInt32(args[3], 16), args[4]); break;
                case "scanrangefile":
                    if (args.Length < 9) { Usage(); return 2; }
                    CmdScanRangeFile(ParseAddr(args[2]), Convert.ToInt32(args[3], 16),
                        int.Parse(args[4]), int.Parse(args[5]), int.Parse(args[6]), int.Parse(args[7]), args[8]); break;
                case "scanpairrange":
                    if (args.Length < 7) { Usage(); return 2; }
                    CmdScanPairRange(int.Parse(args[2]), int.Parse(args[3]), int.Parse(args[4]),
                        int.Parse(args[5]), args[6]); break;
                case "snapvals":
                    if (args.Length < 7) { Usage(); return 2; }
                    CmdSnapVals(int.Parse(args[2]), int.Parse(args[3]),
                        Convert.ToUInt64(args[4], 16), Convert.ToUInt64(args[5], 16), args[6]); break;
                case "cmpvals":
                    if (args.Length < 6) { Usage(); return 2; }
                    CmdCmpVals(args[2], args[3], int.Parse(args[4]), int.Parse(args[5])); break;
                default: Usage(); return 2;
            }
        }
        finally
        {
            CloseHandle(hProc);
        }
        return 0;
    }

    static void Usage()
    {
        Console.WriteLine("MemoryProbe <command> <processName> ...");
        Console.WriteLine("  modules");
        Console.WriteLine("  scan  <int|float|double> <value>");
        Console.WriteLine("  next  <int|float|double> <value>");
        Console.WriteLine("  read  <chain>            chain: base+0x1234,0x10,0x20");
        Console.WriteLine("  watch <chain> <file> [ms]");
        Console.WriteLine("  scanstr <text>           ASCII + UTF-16 occurrences");
        Console.WriteLine("  scanpair <a> <b> <hex>   int A with int B within <hex> bytes");
        Console.WriteLine("  scanpairrange <xmin> <xmax> <ymin> <ymax> <file>  adjacent int pairs in range");
        Console.WriteLine("  snapvals <vmin> <vmax> <addrminHex> <addrmaxHex> <file>  heap int snapshot");
        Console.WriteLine("  cmpvals <fileA> <fileB> <dmin> <dmax>  changed values between snapshots");
        Console.WriteLine("  scanrangefile <addr> <lenHex> <xmin> <xmax> <ymin> <ymax> <file>");
        Console.WriteLine("  scanquad <hp> <mp>       [hp][hp][mp][mp] adjacent + context");
        Console.WriteLine("  refsall <file>           holders of pointers into the listed addresses");
        Console.WriteLine("  dump  <addr> <lenHex>    annotated int32/float window");
        Console.WriteLine("  follow <addr> <lenHex>   walk the qwords at <addr> (player object)");
        Console.WriteLine("  diff   <addr> <lenHex> <ms>  changed dwords while you walk");
        Console.WriteLine("  watchints <addr> <n> <file> <ms>  write n int32s to <file>");
        Console.WriteLine("  ptrs  <addr> [depth]     reverse pointer scan up to module statics");
    }

    static Process FindProcess(string name)
    {
        string n = name.ToLowerInvariant();
        if (n.EndsWith(".exe")) n = n.Substring(0, n.Length - 4);
        foreach (var p in Process.GetProcesses())
        {
            try { if (p.ProcessName.ToLowerInvariant() == n) return p; } catch { }
        }
        return null;
    }

    static List<ModuleInfo> GetModules()
    {
        var list = new List<ModuleInfo>();
        foreach (ProcessModule m in Process.GetProcessById(pid).Modules)
        {
            list.Add(new ModuleInfo { Name = m.ModuleName, Base = (ulong)m.BaseAddress.ToInt64(), Size = (ulong)m.ModuleMemorySize });
        }
        return list;
    }

    static void CmdModules()
    {
        foreach (var m in GetModules())
            Console.WriteLine(string.Format("{0,-40} {1:X16} {2:X8}", m.Name, m.Base, m.Size));
    }

    static bool ReadBytes(ulong addr, byte[] buf)
    {
        IntPtr read;
        return ReadProcessMemory(hProc, (IntPtr)(long)addr, buf, (IntPtr)buf.Length, out read) && read.ToInt64() == buf.Length;
    }

    static bool ReadU64(ulong addr, out ulong v)
    {
        var b = new byte[8];
        v = 0;
        if (!ReadBytes(addr, b)) return false;
        v = BitConverter.ToUInt64(b, 0);
        return true;
    }

    static bool ReadI32(ulong addr, out int v)
    {
        var b = new byte[4];
        v = 0;
        if (!ReadBytes(addr, b)) return false;
        v = BitConverter.ToInt32(b, 0);
        return true;
    }

    static bool ReadF32(ulong addr, out float v)
    {
        var b = new byte[4];
        v = 0;
        if (!ReadBytes(addr, b)) return false;
        v = BitConverter.ToSingle(b, 0);
        return true;
    }

    static string CandidatesPath()
    {
        string dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "MSHack", "mem");
        Directory.CreateDirectory(dir);
        return Path.Combine(dir, "candidates.txt");
    }

    static object ParseValue(string type, string text)
    {
        if (type == "int") return int.Parse(text, CultureInfo.InvariantCulture);
        if (type == "float") return float.Parse(text, CultureInfo.InvariantCulture);
        if (type == "double") return double.Parse(text, CultureInfo.InvariantCulture);
        throw new ArgumentException("type must be int, float or double");
    }

    static bool ValueMatches(byte[] buf, int off, string type, object value)
    {
        if (type == "int") return BitConverter.ToInt32(buf, off) == (int)value;
        if (type == "float")
        {
            float f = BitConverter.ToSingle(buf, off);
            float want = (float)value;
            return Math.Abs(f - want) <= Math.Max(0.01f, Math.Abs(want) * 0.0001f);
        }
        if (type == "double")
        {
            double d = BitConverter.ToDouble(buf, off);
            double want = (double)value;
            return Math.Abs(d - want) <= Math.Max(0.01, Math.Abs(want) * 0.0001);
        }
        return false;
    }

    static void CmdScan(string type, string valText)
    {
        object value = ParseValue(type, valText);
        int size = type == "double" ? 8 : 4;
        int align = type == "double" ? 8 : 4;
        var found = new List<ulong>();
        const int CHUNK = 4 * 1024 * 1024;
        byte[] buf = new byte[CHUNK + 8];
        int scanned = 0, regions = 0;
        ulong addr = 0;
        ulong max = 0x00007FFFFFFFFFFFUL;

        while (addr < max && found.Count < 300000)
        {
            MEMORY_BASIC_INFORMATION mbi;
            IntPtr ret = (IntPtr)VirtualQueryEx(hProc, (IntPtr)(long)addr, out mbi, (IntPtr)Marshal.SizeOf(typeof(MEMORY_BASIC_INFORMATION)));
            if (ret == IntPtr.Zero) break;
            ulong baseAddr = (ulong)mbi.BaseAddress.ToInt64();
            ulong sizeRegion = (ulong)mbi.RegionSize.ToInt64();
            if (sizeRegion == 0) break;
            bool readable = mbi.State == 0x1000 && (mbi.Protect & 0x100) == 0 &&
                ((mbi.Protect & 0x02) != 0 || (mbi.Protect & 0x04) != 0 || (mbi.Protect & 0x20) != 0 || (mbi.Protect & 0x40) != 0 || (mbi.Protect & 0x80) != 0);
            if (readable && sizeRegion >= 1024 && sizeRegion < 512UL * 1024 * 1024)
            {
                regions++;
                ulong off = 0;
                while (off < sizeRegion)
                {
                    int want = (int)Math.Min((ulong)CHUNK, sizeRegion - off);
                    var chunk = new byte[want];
                    IntPtr read;
                    if (ReadProcessMemory(hProc, (IntPtr)(long)(baseAddr + off), chunk, (IntPtr)want, out read) && read.ToInt64() > 0)
                    {
                        int got = (int)read.ToInt64();
                        for (int i = 0; i + size <= got; i += align)
                        {
                            if (ValueMatches(chunk, i, type, value))
                            {
                                found.Add(baseAddr + off + (ulong)i);
                                if (found.Count >= 300000) break;
                            }
                        }
                    }
                    off += (ulong)want;
                }
                scanned += (int)Math.Min(sizeRegion, (ulong)int.MaxValue);
            }
            addr = baseAddr + sizeRegion;
        }

        using (var w = new StreamWriter(CandidatesPath()))
        {
            foreach (var a in found) w.WriteLine(a.ToString("X16"));
        }
        Console.WriteLine("scanned " + (scanned / 1048576) + " MB in " + regions + " regions; candidates=" + found.Count);
        Console.WriteLine("saved to " + CandidatesPath());
    }

    static void CmdNext(string type, string valText)
    {
        object value = ParseValue(type, valText);
        string path = CandidatesPath();
        if (!File.Exists(path)) { Console.WriteLine("no candidates - run scan first"); return; }
        var keep = new List<string>();
        int tested = 0;
        foreach (var line in File.ReadAllLines(path))
        {
            if (line.Trim() == "") continue;
            ulong a = ulong.Parse(line, NumberStyles.HexNumber);
            var b = new byte[8];
            if (!ReadBytes(a, b)) continue;
            tested++;
            if (ValueMatches(b, 0, type, value)) keep.Add(line);
        }
        File.WriteAllLines(path, keep);
        Console.WriteLine("tested " + tested + "; remaining=" + keep.Count);
        foreach (var k in keep.GetRange(0, Math.Min(20, keep.Count))) Console.WriteLine(k);
    }

    // Chain syntax: module+offset,off,off...  module may be "base" for the main module.
    static ulong ResolveChain(string chain, out bool ok)
    {
        ok = false;
        var parts = chain.Split(',');
        string head = parts[0].Trim();
        string module = "base";
        ulong off = 0;
        int plus = head.IndexOf('+');
        if (plus >= 0)
        {
            module = head.Substring(0, plus).Trim();
            off = Convert.ToUInt64(head.Substring(plus + 1).Trim(), 16);
        }
        else off = Convert.ToUInt64(head, 16);

        ulong baseAddr = 0;
        if (module.Equals("base", StringComparison.OrdinalIgnoreCase))
            baseAddr = (ulong)Process.GetProcessById(pid).MainModule.BaseAddress.ToInt64();
        else
        {
            foreach (var m in GetModules())
                if (m.Name.Equals(module, StringComparison.OrdinalIgnoreCase)) { baseAddr = m.Base; break; }
        }
        if (baseAddr == 0) return 0;

        ulong addr = baseAddr + off;
        for (int i = 1; i < parts.Length; i++)
        {
            ulong ptr;
            if (!ReadU64(addr, out ptr)) return 0;
            ulong next = ptr == 0 ? 0 : ptr + Convert.ToUInt64(parts[i].Trim(), 16);
            if (next == 0) return 0;
            addr = next;
        }
        ok = true;
        return addr;
    }

    static void CmdRead(string chain)
    {
        bool ok;
        ulong addr = ResolveChain(chain, out ok);
        if (!ok) { Console.WriteLine("chain unresolved"); return; }
        int iv; float fv; ulong uv;
        ReadI32(addr, out iv);
        ReadF32(addr, out fv);
        ReadU64(addr, out uv);
        Console.WriteLine(string.Format("{0:X16}  int={1}  float={2}  u64={3:X16}", addr, iv, fv, uv));
    }

    static void CmdWatch(string chain, string file, int ms)
    {
        Console.WriteLine("watching " + chain + " -> " + file + " every " + ms + " ms");
        while (true)
        {
            bool ok;
            ulong addr = ResolveChain(chain, out ok);
            if (ok)
            {
                int iv; float fv;
                ReadI32(addr, out iv);
                ReadF32(addr, out fv);
                File.WriteAllText(file, string.Format("{0} {1}", iv, fv));
            }
            System.Threading.Thread.Sleep(ms);
        }
    }

    // ---------------------------------------------------------------------------------
    // Address parsing: "base+1A2B3C", "GameAssembly.dll+1234" or a raw hex address.
    // ---------------------------------------------------------------------------------
    static ulong ModuleBase(string name)
    {
        foreach (var m in GetModules())
            if (m.Name.Equals(name, StringComparison.OrdinalIgnoreCase)) return m.Base;
        return 0;
    }

    static ulong ParseAddr(string s)
    {
        s = s.Trim();
        int plus = s.IndexOf('+');
        if (plus > 0)
        {
            string mod = s.Substring(0, plus).Trim();
            ulong off = Convert.ToUInt64(s.Substring(plus + 1).Trim(), 16);
            ulong b = mod.Equals("base", StringComparison.OrdinalIgnoreCase)
                ? (ulong)Process.GetProcessById(pid).MainModule.BaseAddress.ToInt64()
                : ModuleBase(mod);
            if (b == 0) { Console.WriteLine("module not found: " + mod); return 0; }
            return b + off;
        }
        return Convert.ToUInt64(s, 16);
    }

    // Walks every readable committed region and hands chunks to the callback.
    // Return false from the callback to stop early.
    static void IterateMemory(Func<ulong, byte[], int, bool> onChunk)
    {
        const int CHUNK = 4 * 1024 * 1024;
        ulong max = 0x00007FFFFFFFFFFFUL;
        ulong addr = 0;
        while (addr < max)
        {
            MEMORY_BASIC_INFORMATION mbi;
            IntPtr ret = (IntPtr)VirtualQueryEx(hProc, (IntPtr)(long)addr, out mbi, (IntPtr)Marshal.SizeOf(typeof(MEMORY_BASIC_INFORMATION)));
            if (ret == IntPtr.Zero) break;
            ulong baseAddr = (ulong)mbi.BaseAddress.ToInt64();
            ulong sizeRegion = (ulong)mbi.RegionSize.ToInt64();
            if (sizeRegion == 0) break;
            bool readable = mbi.State == 0x1000 && (mbi.Protect & 0x100) == 0 &&
                ((mbi.Protect & 0x02) != 0 || (mbi.Protect & 0x04) != 0 || (mbi.Protect & 0x20) != 0 || (mbi.Protect & 0x40) != 0 || (mbi.Protect & 0x80) != 0);
            if (readable && sizeRegion >= 1024 && sizeRegion < 1024UL * 1024 * 1024)
            {
                ulong off = 0;
                while (off < sizeRegion)
                {
                    int want = (int)Math.Min((ulong)CHUNK, sizeRegion - off);
                    var chunk = new byte[want];
                    IntPtr read;
                    if (ReadProcessMemory(hProc, (IntPtr)(long)(baseAddr + off), chunk, (IntPtr)want, out read) && read.ToInt64() > 0)
                    {
                        if (!onChunk(baseAddr + off, chunk, (int)read.ToInt64())) return;
                    }
                    off += (ulong)want;
                }
            }
            addr = baseAddr + sizeRegion;
        }
    }

    // ---------------------------------------------------------------------------------
    // Text scan: the character name is a stable anchor inside the player object.
    // ---------------------------------------------------------------------------------
    static bool MatchAt(byte[] buf, int at, byte[] pat)
    {
        for (int k = 0; k < pat.Length; k++) if (buf[at + k] != pat[k]) return false;
        return true;
    }

    static void CmdScanStr(string text)
    {
        byte[] a = Encoding.ASCII.GetBytes(text);
        byte[] u = Encoding.Unicode.GetBytes(text);
        var hits = new List<string>();
        IterateMemory((b, buf, got) =>
        {
            for (int i = 0; i + a.Length <= got; i++)
                if (MatchAt(buf, i, a)) hits.Add((b + (ulong)i).ToString("X16") + " ascii");
            for (int i = 0; i + u.Length <= got; i++)
                if (MatchAt(buf, i, u)) hits.Add((b + (ulong)i).ToString("X16") + " utf16");
            return hits.Count < 2000;
        });
        foreach (var h in hits) Console.WriteLine(h);
        string dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "MSHack", "mem");
        Directory.CreateDirectory(dir);
        File.WriteAllLines(Path.Combine(dir, "strings.txt"), hits);
        Console.WriteLine("hits=" + hits.Count);
    }

    // ---------------------------------------------------------------------------------
    // Annotated window dump: every dword as int32 and float, one line each.
    // ---------------------------------------------------------------------------------
    static void CmdDump(ulong addr, int len)
    {
        if (len <= 0 || len > 1024 * 1024) { Console.WriteLine("bad length"); return; }
        var b = new byte[len];
        if (!ReadBytes(addr, b)) { Console.WriteLine("read failed"); return; }
        for (int off = 0; off + 4 <= len; off += 4)
        {
            int iv = BitConverter.ToInt32(b, off);
            float fv = BitConverter.ToSingle(b, off);
            ulong q = (off + 8 <= len) ? BitConverter.ToUInt64(b, off) : 0;
            Console.WriteLine(string.Format("{0:X16} +{1:X4}  int={2,-12} float={3,-14:0.###} u64={4:X16}", addr + (ulong)off, off, iv, fv, q));
        }
    }

    // ---------------------------------------------------------------------------------
    // Paired scan: find int A with int B within maxDist bytes. The stat block keeps
    // HP/MP together, so (130, 65) narrows the player object down hard.
    // ---------------------------------------------------------------------------------
    static void CmdScanPair(int a, int b, int maxDist)
    {
        var hits = new List<string>();
        var seen = new HashSet<ulong>();
        IterateMemory((baseAddr, buf, got) =>
        {
            var bpos = new List<int>();
            for (int i = 0; i + 4 <= got; i += 4)
                if (BitConverter.ToInt32(buf, i) == b) bpos.Add(i);
            if (bpos.Count == 0) return true;
            for (int i = 0; i + 4 <= got; i += 4)
            {
                if (BitConverter.ToInt32(buf, i) != a) continue;
                int k = bpos.BinarySearch(i - maxDist);
                if (k < 0) k = ~k;
                if (k < bpos.Count && Math.Abs(bpos[k] - i) <= maxDist)
                {
                    ulong addr = baseAddr + (ulong)i;
                    if (seen.Add(addr)) hits.Add(addr.ToString("X16") + " dist=" + (bpos[k] - i));
                }
                if (hits.Count >= 8000) return false;
            }
            return true;
        });
        string dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "MSHack", "mem");
        Directory.CreateDirectory(dir);
        File.WriteAllLines(Path.Combine(dir, "pairs.txt"), hits);
        foreach (var h in hits) Console.WriteLine(h);
        Console.WriteLine("pairs=" + hits.Count);
    }

    // ---------------------------------------------------------------------------------
    // Range pair scan: every 4-byte-aligned int pair (x, y) whose two values fall in
    // the given ranges, in every readable private region. Used to find the monster
    // objects: they store world x/y the same way the player does, so a window around
    // the player's live position catches the mobs standing near it.
    // ---------------------------------------------------------------------------------
    static void CmdScanPairRange(int xmin, int xmax, int ymin, int ymax, string file)
    {
        var hits = new List<string>();
        IterateMemory((baseAddr, buf, got) =>
        {
            for (int i = 0; i + 8 <= got; i += 4)
            {
                int x = BitConverter.ToInt32(buf, i), y = BitConverter.ToInt32(buf, i + 4);
                if (x < xmin || x > xmax || y < ymin || y > ymax) continue;
                hits.Add((baseAddr + (ulong)i).ToString("X16") + " " + x + " " + y);
                if (hits.Count >= 60000) return false;
            }
            return true;
        });
        File.WriteAllLines(file, hits);
        Console.WriteLine("pairrange hits=" + hits.Count + " -> " + file);
    }

    // ---------------------------------------------------------------------------------
    // Value snapshots for "changed value" scans (Cheat Engine's increased/decreased).
    // snapvals writes every 4-aligned int32 in [vmin..vmax] from private heap pages in
    // the address window as "addr value". cmpvals diffs two snapshots and prints the
    // addresses whose value changed by a delta in [dmin..dmax], plus the addresses
    // that disappeared (value left the range / block freed).
    // ---------------------------------------------------------------------------------
    static void CmdSnapVals(int vmin, int vmax, ulong amin, ulong amax, string file)
    {
        if (vmax <= vmin || amax <= amin) { Console.WriteLine("bad args"); return; }
        const int CHUNK = 4 * 1024 * 1024;
        var sb = new List<string>();
        ulong addr = amin;
        while (addr < amax && sb.Count < 4000000)
        {
            MEMORY_BASIC_INFORMATION mbi;
            IntPtr ret = (IntPtr)VirtualQueryEx(hProc, (IntPtr)(long)addr, out mbi, (IntPtr)Marshal.SizeOf(typeof(MEMORY_BASIC_INFORMATION)));
            if (ret == IntPtr.Zero) break;
            ulong baseAddr = (ulong)mbi.BaseAddress.ToInt64();
            ulong sizeRegion = (ulong)mbi.RegionSize.ToInt64();
            if (sizeRegion == 0) break;
            bool priv = mbi.State == 0x1000 && mbi.Type == 0x20000 && (mbi.Protect & 0x100) == 0 &&
                ((mbi.Protect & 0x02) != 0 || (mbi.Protect & 0x04) != 0 || (mbi.Protect & 0x20) != 0 ||
                 (mbi.Protect & 0x40) != 0 || (mbi.Protect & 0x80) != 0);
            if (priv && sizeRegion >= 4096 && sizeRegion < 1024UL * 1024 * 1024)
            {
                ulong off = 0;
                while (off < sizeRegion && sb.Count < 4000000)
                {
                    int want = (int)Math.Min((ulong)CHUNK, sizeRegion - off);
                    var buf = new byte[want];
                    IntPtr read;
                    if (ReadProcessMemory(hProc, (IntPtr)(long)(baseAddr + off), buf, (IntPtr)want, out read) && read.ToInt64() > 0)
                    {
                        int got = (int)read.ToInt64();
                        for (int i = 0; i + 4 <= got; i += 4)
                        {
                            int v = BitConverter.ToInt32(buf, i);
                            if (v < vmin || v > vmax) continue;
                            sb.Add((baseAddr + off + (ulong)i).ToString("X16") + " " + v);
                            if (sb.Count >= 4000000) break;
                        }
                    }
                    off += (ulong)want;
                }
            }
            addr = baseAddr + sizeRegion;
            if (addr < amin) break;
        }
        File.WriteAllLines(file, sb);
        Console.WriteLine("snapvals " + sb.Count + " -> " + file);
    }

    static void CmdCmpVals(string fa, string fb, int dmin, int dmax)
    {
        var A = new Dictionary<ulong, int>();
        foreach (var line in File.ReadAllLines(fa))
        {
            var p = line.Split(' ');
            if (p.Length < 2) continue;
            ulong a; int v;
            if (ulong.TryParse(p[0], NumberStyles.HexNumber, CultureInfo.InvariantCulture, out a) && int.TryParse(p[1], out v))
                A[a] = v;
        }
        var B = new Dictionary<ulong, int>();
        foreach (var line in File.ReadAllLines(fb))
        {
            var p = line.Split(' ');
            if (p.Length < 2) continue;
            ulong a; int v;
            if (ulong.TryParse(p[0], NumberStyles.HexNumber, CultureInfo.InvariantCulture, out a) && int.TryParse(p[1], out v))
                B[a] = v;
        }
        int n = 0, gone = 0;
        foreach (var kv in A)
        {
            int v2;
            if (B.TryGetValue(kv.Key, out v2))
            {
                int d = v2 - kv.Value;
                if (d >= dmin && d <= dmax)
                {
                    Console.WriteLine(kv.Key.ToString("X16") + " " + kv.Value + " -> " + v2 + " d=" + d);
                    n++;
                }
            }
            else
            {
                gone++;
                if (gone <= 60) Console.WriteLine(kv.Key.ToString("X16") + " " + kv.Value + " GONE");
            }
        }
        Console.WriteLine("changed=" + n + " gone=" + gone + " (A=" + A.Count + " B=" + B.Count + ")");
    }

    // ---------------------------------------------------------------------------------
    // Quad scan: HP, MaxHP, MP, MaxMP adjacent in either order. Prints the 12 dwords
    // around each hit so the position pair can be spotted in the same round.
    // ---------------------------------------------------------------------------------
    static void CmdScanQuad(int a, int b)
    {
        var hits = new List<ulong>();
        IterateMemory((baseAddr, buf, got) =>
        {
            for (int i = 0; i + 16 <= got; i += 4)
            {
                int v0 = BitConverter.ToInt32(buf, i), v1 = BitConverter.ToInt32(buf, i + 4);
                int v2 = BitConverter.ToInt32(buf, i + 8), v3 = BitConverter.ToInt32(buf, i + 12);
                if ((v0 == a && v1 == a && v2 == b && v3 == b) || (v0 == b && v1 == b && v2 == a && v3 == a))
                    hits.Add(baseAddr + (ulong)i);
                if (hits.Count >= 500) return false;
            }
            return true;
        });
        foreach (var h in hits)
        {
            Console.Write(h.ToString("X16") + " :");
            ulong start = h >= 48 ? h - 48 : h;
            var buf = new byte[96];
            if (ReadBytes(start, buf))
            {
                for (int i = 0; i < 96; i += 4)
                {
                    if (start + (ulong)i == h) Console.Write(" |");
                    Console.Write(" " + BitConverter.ToInt32(buf, i));
                }
            }
            Console.WriteLine();
        }
        string dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "MSHack", "mem");
        Directory.CreateDirectory(dir);
        File.WriteAllLines(Path.Combine(dir, "quads.txt"), hits.ConvertAll(x => x.ToString("X16")));
        Console.WriteLine("quads=" + hits.Count);
    }

    // ---------------------------------------------------------------------------------
    // RefsAll: one pass over memory, find every qword that points into the range of
    // any address listed in <file> (strings.txt). The holder of the player's name
    // pointer is the player object.
    // ---------------------------------------------------------------------------------
    static void CmdRefsAll(string file)
    {
        var targets = new List<ulong>();
        foreach (var line in File.ReadAllLines(file))
        {
            string t = line.Trim();
            if (t == "") continue;
            int sp = t.IndexOf(' ');
            string hex = sp > 0 ? t.Substring(0, sp) : t;
            ulong v;
            if (ulong.TryParse(hex, NumberStyles.HexNumber, CultureInfo.InvariantCulture, out v) && v > 0x10000)
                targets.Add(v);
        }
        if (targets.Count == 0) { Console.WriteLine("no targets in " + file); return; }
        targets.Sort();
        var hits = new List<string>();
        IterateMemory((b, buf, got) =>
        {
            for (int i = 0; i + 8 <= got; i += 8)
            {
                ulong v = BitConverter.ToUInt64(buf, i);
                if (v < 0x10000 || v > 0x00007FFFFFFFFFFFUL) continue;
                int k = LowerBound(targets, v > 0x40 ? v - 0x40 : 0);
                if (k < targets.Count && targets[k] <= v + 0x40)
                    hits.Add((b + (ulong)i).ToString("X16") + " -> " + targets[k].ToString("X16") + " (+" + ((long)v - (long)targets[k]) + ")");
                if (hits.Count >= 4000) return false;
            }
            return true;
        });
        foreach (var h in hits) Console.WriteLine(h);
        Console.WriteLine("refs=" + hits.Count);
    }

    // ---------------------------------------------------------------------------------
    // Range: sample a window for N ms and print every dword whose value moved but
    // only by a sane delta. Walk during the window; the coordinates are the offsets
    // whose span matches the walk.
    // ---------------------------------------------------------------------------------
    static void CmdRange(ulong addr, int len, int ms)
    {
        if (len <= 0 || len > 1024 * 1024 || ms < 200) { Console.WriteLine("bad args"); return; }
        int n = Math.Max(4, ms / 100);
        int count = len / 4;
        var mn = new int[count];
        var mx = new int[count];
        var b = new byte[len];
        int fails = 0;
        Console.WriteLine("sampling " + count + " dwords for " + ms + " ms - move the character now");
        for (int s = 0; s < n; s++)
        {
            if (ReadBytes(addr, b))
            {
                for (int i = 0; i < count; i++)
                {
                    int v = BitConverter.ToInt32(b, i * 4);
                    if (s == 0) { mn[i] = v; mx[i] = v; }
                    else
                    {
                        if (v < mn[i]) mn[i] = v;
                        if (v > mx[i]) mx[i] = v;
                    }
                }
            }
            else fails++;
            System.Threading.Thread.Sleep(Math.Max(20, ms / n));
        }
        for (int i = 0; i < count; i++)
        {
            if (mx[i] == mn[i]) continue;
            float fa = BitConverter.ToSingle(BitConverter.GetBytes(mn[i]), 0);
            float fb = BitConverter.ToSingle(BitConverter.GetBytes(mx[i]), 0);
            Console.WriteLine(string.Format("+{0:X4}  int {1}..{2}  float {3:0.###}..{4:0.###}", i * 4, mn[i], mx[i], fa, fb));
        }
        Console.WriteLine("samples=" + n + " readFails=" + fails);
    }

    // ---------------------------------------------------------------------------------
    // HuntFile: for each address in <file>, read a window and print only the offsets
    // holding one of three values. Used to check every name-pointer holder for the
    // stat block in one pass.
    // ---------------------------------------------------------------------------------
    static void CmdHuntFile(string file, int len, int v1, int v2, int v3)
    {
        if (!File.Exists(file)) { Console.WriteLine("missing " + file); return; }
        foreach (var line in File.ReadAllLines(file))
        {
            string t = line.Trim();
            if (t == "") continue;
            int sp = t.IndexOf(' ');
            if (sp > 0) t = t.Substring(0, sp);
            ulong a;
            if (!ulong.TryParse(t, NumberStyles.HexNumber, CultureInfo.InvariantCulture, out a)) continue;
            var b = new byte[len];
            if (!ReadBytes(a, b)) continue;
            var hits = new List<string>();
            for (int off = 0; off + 4 <= len; off += 4)
            {
                int v = BitConverter.ToInt32(b, off);
                if (v == v1 || (v2 != 0 && v == v2) || (v3 != 0 && v == v3))
                    hits.Add("+" + off.ToString("X4") + "=" + v);
            }
            if (hits.Count > 0) Console.WriteLine(a.ToString("X16") + " : " + string.Join(" ", hits.ToArray()));
        }
    }

    // ---------------------------------------------------------------------------------
    // CheckList: read the int at every address in <file> and print those whose value
    // now falls in [vmin, vmax]. Run after taking damage on the 130/65 pair list to
    // find the player's HP field.
    // ---------------------------------------------------------------------------------
    static void CmdCheckList(string file, int vmin, int vmax)
    {
        if (!File.Exists(file)) { Console.WriteLine("missing " + file); return; }
        int n = 0;
        foreach (var line in File.ReadAllLines(file))
        {
            string t = line.Trim();
            if (t == "") continue;
            int sp = t.IndexOf(' ');
            if (sp > 0) t = t.Substring(0, sp);
            ulong a;
            if (!ulong.TryParse(t, NumberStyles.HexNumber, CultureInfo.InvariantCulture, out a)) continue;
            int v;
            if (!ReadI32(a, out v)) continue;
            if (v >= vmin && v <= vmax)
            {
                Console.WriteLine(a.ToString("X16") + " : " + v);
                n++;
            }
        }
        Console.WriteLine("in range: " + n);
    }

    // ---------------------------------------------------------------------------------
    // ScanHex: raw byte-pattern search. Used for 16-bit stats
    // (HP,MaxHP,MP,MaxMP as words) which a 32-bit value scan cannot see.
    // ---------------------------------------------------------------------------------
    static void CmdScanHex(string hex)
    {
        hex = hex.Replace(" ", "").Replace("-", "");
        if (hex.Length < 4 || hex.Length % 2 != 0) { Console.WriteLine("bad hex"); return; }
        var pat = new byte[hex.Length / 2];
        for (int i = 0; i < pat.Length; i++) pat[i] = Convert.ToByte(hex.Substring(i * 2, 2), 16);
        var hits = new List<ulong>();
        IterateMemory((b, buf, got) =>
        {
            for (int i = 0; i + pat.Length <= got; i++)
                if (MatchAt(buf, i, pat)) hits.Add(b + (ulong)i);
            return hits.Count < 2000;
        });
        foreach (var h in hits) Console.WriteLine(h.ToString("X16"));
        string dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "MSHack", "mem");
        Directory.CreateDirectory(dir);
        File.WriteAllLines(Path.Combine(dir, "hexhits.txt"), hits.ConvertAll(x => x.ToString("X16")));
        Console.WriteLine("hits=" + hits.Count);
    }

    // ---------------------------------------------------------------------------------
    // RangeFile: sample a window at every address listed in <file> and print the
    // dwords that changed. One player walk tells us which object is the character.
    // ---------------------------------------------------------------------------------
    static void CmdRangeFile(string file, int len, int ms)
    {
        if (!File.Exists(file)) { Console.WriteLine("missing " + file); return; }
        var addrs = new List<ulong>();
        foreach (var line in File.ReadAllLines(file))
        {
            string t = line.Trim();
            if (t == "") continue;
            int sp = t.IndexOf(' ');
            if (sp > 0) t = t.Substring(0, sp);
            ulong a;
            if (ulong.TryParse(t, NumberStyles.HexNumber, CultureInfo.InvariantCulture, out a) && a > 0x10000) addrs.Add(a);
        }
        if (addrs.Count == 0 || len <= 0 || len > 0x10000) { Console.WriteLine("bad args"); return; }
        int count = len / 4, na = addrs.Count;
        var mn = new int[na][];
        var mx = new int[na][];
        for (int a = 0; a < na; a++) { mn[a] = new int[count]; mx[a] = new int[count]; }
        var b = new byte[len];
        int n = Math.Max(4, ms / 200);
        Console.WriteLine("sampling " + na + " objects x " + count + " dwords for " + ms + " ms - move now");
        for (int s = 0; s < n; s++)
        {
            for (int a = 0; a < na; a++)
            {
                if (!ReadBytes(addrs[a], b)) continue;
                for (int i = 0; i < count; i++)
                {
                    int v = BitConverter.ToInt32(b, i * 4);
                    if (s == 0) { mn[a][i] = v; mx[a][i] = v; }
                    else
                    {
                        if (v < mn[a][i]) mn[a][i] = v;
                        if (v > mx[a][i]) mx[a][i] = v;
                    }
                }
            }
            System.Threading.Thread.Sleep(Math.Max(20, ms / n));
        }
        for (int a = 0; a < na; a++)
        {
            string s = "";
            int shown = 0;
            for (int i = 0; i < count && shown < 8; i++)
            {
                if (mx[a][i] == mn[a][i]) continue;
                float fa = BitConverter.ToSingle(BitConverter.GetBytes(mn[a][i]), 0);
                float fb = BitConverter.ToSingle(BitConverter.GetBytes(mx[a][i]), 0);
                s += " +" + (i * 4).ToString("X4") + " i" + mn[a][i] + ".." + mx[a][i] + " f" + fa.ToString("0.#") + ".." + fb.ToString("0.#") + " |";
                shown++;
            }
            if (shown > 0) Console.WriteLine(addrs[a].ToString("X16") + " :" + s);
        }
    }

    // ---------------------------------------------------------------------------------
    // WalkPair: snapshot every plausible float (x,y) pair in memory, let the player
    // walk, then report the pairs whose X moved while Y stayed. That is the world
    // position of the character, without needing any pointer chain.
    // ---------------------------------------------------------------------------------
    static void CmdWalkPair(int ms, float minD, float maxD, float xmin, float xmax, float ymin, float ymax)
    {
        if (ms < 1000) { Console.WriteLine("bad ms"); return; }
        var addrs = new List<ulong>();
        var oldx = new List<float>();
        var oldy = new List<float>();
        IterateMemory((b, buf, got) =>
        {
            for (int i = 0; i + 8 <= got; i += 4)
            {
                float f1 = BitConverter.ToSingle(buf, i);
                float f2 = BitConverter.ToSingle(buf, i + 4);
                if (f1 < xmin || f1 > xmax || f2 < ymin || f2 > ymax) continue;
                if (f1 == 0f || f2 == 0f) continue;
                addrs.Add(b + (ulong)i);
                oldx.Add(f1);
                oldy.Add(f2);
            }
            return addrs.Count < 30000000;
        });
        Console.WriteLine("snapshot " + addrs.Count + " float pairs; WALK NOW for " + ms + " ms");
        System.Threading.Thread.Sleep(ms);
        int hits = 0;
        var bb = new byte[8];
        for (int k = 0; k < addrs.Count; k++)
        {
            if (!ReadBytes(addrs[k], bb)) continue;
            float nx = BitConverter.ToSingle(bb, 0), ny = BitConverter.ToSingle(bb, 4);
            float dx = nx - oldx[k], dy = ny - oldy[k];
            if (Math.Abs(dy) <= 3 && Math.Abs(dx) >= minD && Math.Abs(dx) <= maxD
                && nx >= xmin && nx <= xmax && ny >= ymin && ny <= ymax)
            {
                Console.WriteLine(addrs[k].ToString("X16") + "  " + oldx[k].ToString("0.###") + "," + oldy[k].ToString("0.###") +
                    " -> " + nx.ToString("0.###") + "," + ny.ToString("0.###") + "  dx=" + dx.ToString("0.#"));
                hits++;
                if (hits >= 500) break;
            }
        }
        Console.WriteLine("pairs=" + addrs.Count + " hits=" + hits);
    }

    // ---------------------------------------------------------------------------------
    // SnapSave / Compare: two-step walk scan. SnapSave writes every plausible float
    // (x,y) pair to a file; Compare re-reads them later (page-batched) and prints the
    // pairs whose X moved while Y stayed. Timing-independent: walk between the two.
    // ---------------------------------------------------------------------------------
    static void CmdSnapSave(string file, float xmin, float xmax, float ymin, float ymax)
    {
        long n = 0;
        using (var fs = new FileStream(file, FileMode.Create, FileAccess.Write, FileShare.Read, 1 << 20))
        using (var w = new BinaryWriter(fs))
        {
            IterateMemory((b, buf, got) =>
            {
                for (int i = 0; i + 8 <= got; i += 4)
                {
                    float f1 = BitConverter.ToSingle(buf, i);
                    float f2 = BitConverter.ToSingle(buf, i + 4);
                    if (f1 < xmin || f1 > xmax || f2 < ymin || f2 > ymax) continue;
                    if (f1 == 0f || f2 == 0f) continue;
                    w.Write(b + (ulong)i);
                    w.Write(f1);
                    w.Write(f2);
                    n++;
                }
                return true;
            });
        }
        Console.WriteLine("saved " + n + " pairs to " + file);
    }

    static void CmdCompare(string file, float minD, float maxD, float xmin, float xmax, float ymin, float ymax)
    {
        if (!File.Exists(file)) { Console.WriteLine("missing " + file); return; }
        var addrs = new List<ulong>();
        var ox = new List<float>();
        var oy = new List<float>();
        using (var fs = new FileStream(file, FileMode.Open, FileAccess.Read, FileShare.Read, 1 << 20))
        using (var r = new BinaryReader(fs))
        {
            while (fs.Position + 16 <= fs.Length)
            {
                addrs.Add(r.ReadUInt64());
                ox.Add(r.ReadSingle());
                oy.Add(r.ReadSingle());
            }
        }
        var page = new byte[4096];
        ulong curPage = 0;
        bool havePage = false;
        var hitAddr = new List<ulong>();
        var hitNx = new List<float>();
        var hitNy = new List<float>();
        var hitOx = new List<float>();
        var hitOy = new List<float>();
        int badPages = 0;
        for (int k = 0; k < addrs.Count; k++)
        {
            ulong a = addrs[k];
            ulong pg = a & 0xFFFFFFFFFFFFF000UL;
            if (!havePage || pg != curPage)
            {
                if (!ReadBytes(pg, page)) { havePage = false; badPages++; continue; }
                curPage = pg;
                havePage = true;
            }
            int off = (int)(a - pg);
            if (off + 8 > 4096) continue;
            float nx = BitConverter.ToSingle(page, off), ny = BitConverter.ToSingle(page, off + 4);
            float dx = nx - ox[k], dy = ny - oy[k];
            if (Math.Abs(dy) <= 3 && Math.Abs(dx) >= minD && Math.Abs(dx) <= maxD
                && nx >= xmin && nx <= xmax && ny >= ymin && ny <= ymax)
            {
                hitAddr.Add(a); hitNx.Add(nx); hitNy.Add(ny); hitOx.Add(ox[k]); hitOy.Add(oy[k]);
                if (hitAddr.Count >= 5000) break;
            }
        }
        Console.WriteLine("raw candidates=" + hitAddr.Count);
        // The character stops when the player stops; mobs keep walking. A pair that
        // still holds the same value 2.5 s later is a stopped object - the player.
        System.Threading.Thread.Sleep(2500);
        int hits = 0;
        var bb = new byte[8];
        for (int k = 0; k < hitAddr.Count; k++)
        {
            if (!ReadBytes(hitAddr[k], bb)) continue;
            float sx = BitConverter.ToSingle(bb, 0), sy = BitConverter.ToSingle(bb, 4);
            if (Math.Abs(sx - hitNx[k]) > 0.01f || Math.Abs(sy - hitNy[k]) > 0.01f) continue;
            Console.WriteLine(hitAddr[k].ToString("X16") + "  " + hitOx[k].ToString("0.###") + "," + hitOy[k].ToString("0.###") +
                " -> " + sx.ToString("0.###") + "," + sy.ToString("0.###") + "  dx=" + (sx - hitOx[k]).ToString("0.#"));
            hits++;
        }
        Console.WriteLine("compared=" + addrs.Count + " hits=" + hits + " badPages=" + badPages);
    }

    // ---------------------------------------------------------------------------------
    // Walk: focus the client and hold an arrow key for N ms. Lets the scan drive the
    // character itself, so snapshot/walk/compare run back-to-back with exact timing.
    // ---------------------------------------------------------------------------------
    static void SendKey(ushort vk, bool up)
    {
        var inp = new INPUT
        {
            type = 1,
            wVk = vk,
            wScan = (ushort)MapVirtualKey(vk, 0),
            dwFlags = (up ? 2u : 0u),
            dwExtraInfo = IntPtr.Zero
        };
        SendInput(1, new[] { inp }, Marshal.SizeOf(typeof(INPUT)));
    }

    static bool ForceFocus(IntPtr h)
    {
        uint fgThread = GetWindowThreadProcessId(GetForegroundWindow(), IntPtr.Zero);
        uint myThread = GetCurrentThreadId();
        if (fgThread != 0) AttachThreadInput(myThread, fgThread, true);
        ShowWindow(h, 9);
        SetForegroundWindow(h);
        if (fgThread != 0) AttachThreadInput(myThread, fgThread, false);
        System.Threading.Thread.Sleep(300);
        return GetForegroundWindow() == h;
    }

    static void CmdWalkKey(string key, int ms)
    {
        IntPtr h = IntPtr.Zero;
        EnumWindows((w, l) =>
        {
            uint wp; GetWindowThreadProcessId(w, out wp);
            if (wp != (uint)pid || !IsWindowVisible(w)) return true;
            var cls = new StringBuilder(256); GetClassName(w, cls, 256);
            if (cls.ToString().StartsWith("MapleStory", StringComparison.OrdinalIgnoreCase)) { h = w; return false; }
            return true;
        }, IntPtr.Zero);
        if (h == IntPtr.Zero) { Console.WriteLine("game window not found"); return; }
        bool focused = ForceFocus(h);
        byte vk = 0x27;
        if (key == "left") vk = 0x25;
        else if (key == "up") vk = 0x26;
        else if (key == "down") vk = 0x28;
        else if (key == "jump") vk = 0x20;
        else if (key == "attack") vk = 0x41;
        else if (key == "potion") vk = 0x31;
        else if (key == "enter") vk = 0x0D;
        Console.WriteLine("hwnd=" + h.ToInt64().ToString("X8") + " iconic=" + IsIconic(h) + " focused=" + focused + " key=" + key + " ms=" + ms);
        if (ms < 50) ms = 50;
        if (!focused)
        {
            // Foreground lock: try posted key messages (works for clients that read
            // the window queue; DirectInput clients will ignore them).
            PostMessage(h, 0x0100, (IntPtr)vk, IntPtr.Zero);
            System.Threading.Thread.Sleep(ms);
            PostMessage(h, 0x0101, (IntPtr)vk, IntPtr.Zero);
            System.Threading.Thread.Sleep(200);
            Console.WriteLine("sent via PostMessage (not focused)");
            return;
        }
        SendKey(vk, false);
        System.Threading.Thread.Sleep(ms);
        SendKey(vk, true);
        System.Threading.Thread.Sleep(200);
        Console.WriteLine("walk done; fg=" + (GetForegroundWindow() == h));
    }

    // ---------------------------------------------------------------------------------
    // Integer variant of SnapSave / Compare. Classic MapleStory keeps positions as
    // int32 pairs; the modern client may keep a second copy in the engine struct.
    // ---------------------------------------------------------------------------------
    static void CmdSnapInt(string file, int xmin, int xmax, int ymin, int ymax)
    {
        long n = 0;
        using (var fs = new FileStream(file, FileMode.Create, FileAccess.Write, FileShare.Read, 1 << 20))
        using (var w = new BinaryWriter(fs))
        {
            IterateMemory((b, buf, got) =>
            {
                for (int i = 0; i + 8 <= got; i += 4)
                {
                    int v1 = BitConverter.ToInt32(buf, i);
                    int v2 = BitConverter.ToInt32(buf, i + 4);
                    if (v1 < xmin || v1 > xmax || v2 < ymin || v2 > ymax) continue;
                    if (v1 == 0 || v2 == 0) continue;
                    w.Write(b + (ulong)i);
                    w.Write(v1);
                    w.Write(v2);
                    n++;
                }
                return true;
            });
        }
        Console.WriteLine("saved " + n + " int pairs to " + file);
    }

    static void CmdCmpInt(string file, int minD, int maxD, int xmin, int xmax, int ymin, int ymax)
    {
        if (!File.Exists(file)) { Console.WriteLine("missing " + file); return; }
        var addrs = new List<ulong>();
        var ox = new List<int>();
        var oy = new List<int>();
        using (var fs = new FileStream(file, FileMode.Open, FileAccess.Read, FileShare.Read, 1 << 20))
        using (var r = new BinaryReader(fs))
        {
            while (fs.Position + 16 <= fs.Length)
            {
                addrs.Add(r.ReadUInt64());
                ox.Add(r.ReadInt32());
                oy.Add(r.ReadInt32());
            }
        }
        var page = new byte[4096];
        ulong curPage = 0;
        bool havePage = false;
        var ha = new List<ulong>();
        var hnx = new List<int>();
        var hny = new List<int>();
        var hox = new List<int>();
        var hoy = new List<int>();
        int badPages = 0;
        for (int k = 0; k < addrs.Count; k++)
        {
            ulong a = addrs[k];
            ulong pg = a & 0xFFFFFFFFFFFFF000UL;
            if (!havePage || pg != curPage)
            {
                if (!ReadBytes(pg, page)) { havePage = false; badPages++; continue; }
                curPage = pg;
                havePage = true;
            }
            int off = (int)(a - pg);
            if (off + 8 > 4096) continue;
            int nx = BitConverter.ToInt32(page, off), ny = BitConverter.ToInt32(page, off + 4);
            int dx = nx - ox[k], dy = ny - oy[k];
            if (dy == 0 && Math.Abs(dx) >= minD && Math.Abs(dx) <= maxD
                && nx >= xmin && nx <= xmax && ny >= ymin && ny <= ymax)
            {
                ha.Add(a); hnx.Add(nx); hny.Add(ny); hox.Add(ox[k]); hoy.Add(oy[k]);
                if (ha.Count >= 5000) break;
            }
        }
        Console.WriteLine("raw candidates=" + ha.Count);
        System.Threading.Thread.Sleep(2500);
        int hits = 0;
        var bb = new byte[8];
        for (int k = 0; k < ha.Count; k++)
        {
            if (!ReadBytes(ha[k], bb)) continue;
            int sx = BitConverter.ToInt32(bb, 0), sy = BitConverter.ToInt32(bb, 4);
            if (sx != hnx[k] || sy != hny[k]) continue;
            Console.WriteLine(ha[k].ToString("X16") + "  " + hox[k] + "," + hoy[k] + " -> " + sx + "," + sy + "  dx=" + (sx - hox[k]));
            hits++;
        }
        Console.WriteLine("compared=" + addrs.Count + " hits=" + hits + " badPages=" + badPages);
    }

    // ---------------------------------------------------------------------------------
    // WatchShort: write a 16-bit value (the EXP counter lives at an odd offset) to a
    // file every ms. The bot reads this as an exact kill signal.
    // ---------------------------------------------------------------------------------
    static void CmdWatchShort(ulong addr, string file, int ms)
    {
        Console.WriteLine("watching short at " + addr.ToString("X16") + " -> " + file);
        var b = new byte[2];
        while (true)
        {
            if (ReadBytes(addr, b))
            {
                try { File.WriteAllText(file, BitConverter.ToUInt16(b, 0).ToString(CultureInfo.InvariantCulture)); } catch { }
            }
            System.Threading.Thread.Sleep(ms);
        }
    }

    // ---------------------------------------------------------------------------------
    // WatchState: one file with the player position (two int32) and the 16-bit EXP
    // counter read from the high word of the int at <expWordAddr>.
    // ---------------------------------------------------------------------------------
    static void CmdWatchState(string file, int ms, ulong posAddr, ulong expAddr)
    {
        Console.WriteLine("watching state at " + posAddr.ToString("X16") + " / " + expAddr.ToString("X16") + " -> " + file);
        var b = new byte[8];
        var sb = new StringBuilder();
        while (true)
        {
            sb.Length = 0;
            if (ReadBytes(posAddr, b))
                sb.Append(BitConverter.ToInt32(b, 0)).Append(' ').Append(BitConverter.ToInt32(b, 4));
            else
                sb.Append("-1 -1");
            sb.Append(' ');
            if (ReadBytes(expAddr, b))
                sb.Append((BitConverter.ToInt32(b, 0) >> 16) & 0xFFFF);
            else
                sb.Append("-1");
            try { File.WriteAllText(file, sb.ToString()); } catch { }
            System.Threading.Thread.Sleep(ms);
        }
    }

    // ---------------------------------------------------------------------------------
    // File-output variants: the agent's stdout plumbing has proven fragile, so the
    // exploration commands write their result straight to a file.
    // ---------------------------------------------------------------------------------
    static void CmdDumpFile(ulong addr, int len, string file)
    {
        if (len <= 0 || len > 1024 * 1024) { File.WriteAllText(file, "bad length"); return; }
        var b = new byte[len];
        if (!ReadBytes(addr, b)) { File.WriteAllText(file, "read failed"); return; }
        var sb = new StringBuilder();
        for (int off = 0; off + 4 <= len; off += 4)
        {
            int iv = BitConverter.ToInt32(b, off);
            float fv = BitConverter.ToSingle(b, off);
            sb.AppendFormat("{0:X16} +{1:X4}  int={2,-12} float={3}\n", addr + (ulong)off, off, iv, fv);
        }
        File.WriteAllText(file, sb.ToString());
    }

    static void CmdFollowFile(ulong addr, int len, string file)
    {
        if (len <= 0 || len > 1024 * 1024) { File.WriteAllText(file, "bad length"); return; }
        var b = new byte[len];
        if (!ReadBytes(addr, b)) { File.WriteAllText(file, "read failed"); return; }
        var sb = new StringBuilder();
        for (int off = 0; off + 8 <= len; off += 8)
        {
            ulong v = BitConverter.ToUInt64(b, off);
            if (v < 0x10000 || v > 0x00007FFFFFFFFFFFUL) continue;
            sb.AppendFormat("{0:X16} +{1:X4} -> {2:X16}\n", addr + (ulong)off, off, v);
        }
        File.WriteAllText(file, sb.ToString());
    }

    // ---------------------------------------------------------------------------------
    // Region pair scan: every aligned int32 (x,y) pair inside a memory range whose
    // values fall in the given boxes. Writes "addr x y" lines to <file>.
    // ---------------------------------------------------------------------------------
    static void CmdScanRangeFile(ulong addr, int len, int xmin, int xmax, int ymin, int ymax, string file)
    {
        var sb = new StringBuilder();
        var b = new byte[4096];
        for (int off = 0; off < len; off += b.Length)
        {
            int want = Math.Min(b.Length, len - off);
            if (!ReadBytes(addr + (ulong)off, b)) { sb.AppendFormat("{0:X16} unreadable\n", addr + (ulong)off); continue; }
            for (int i = 0; i + 8 <= want; i += 4)
            {
                int x = BitConverter.ToInt32(b, i), y = BitConverter.ToInt32(b, i + 4);
                if (x >= xmin && x <= xmax && y >= ymin && y <= ymax)
                    sb.AppendFormat("{0:X16} {1} {2}\n", addr + (ulong)(off + i), x, y);
            }
        }
        File.WriteAllText(file, sb.ToString());
    }

    // ---------------------------------------------------------------------------------
    // Click a client coordinate in the process's main window (used to press the
    // bot's Start button from the elevated helper).
    // ---------------------------------------------------------------------------------
    static void CmdClickWindow(int x, int y)
    {
        IntPtr h = IntPtr.Zero;
        EnumWindows((w, l) =>
        {
            uint wp; GetWindowThreadProcessId(w, out wp);
            if (wp != (uint)pid || !IsWindowVisible(w)) return true;
            h = w; return false;
        }, IntPtr.Zero);
        if (h == IntPtr.Zero) { Console.WriteLine("window not found"); return; }
        ForceFocus(h);
        RECT r; GetClientRect(h, out r);
        var p = new POINT { X = x, Y = y };
        ClientToScreen(h, ref p);
        SetCursorPos(p.X, p.Y);
        System.Threading.Thread.Sleep(120);
        mouse_event(0x0002, 0, 0, 0, UIntPtr.Zero);
        System.Threading.Thread.Sleep(60);
        mouse_event(0x0004, 0, 0, 0, UIntPtr.Zero);
        Console.WriteLine("clicked " + x + "," + y + " in hwnd=" + h.ToInt64().ToString("X8") + " client=" + (r.Right - r.Left) + "x" + (r.Bottom - r.Top));
    }

    // ---------------------------------------------------------------------------------
    // Screenshot the process's client area to a PNG.
    // ---------------------------------------------------------------------------------
    static void CmdShot(string file)
    {
        IntPtr h = IntPtr.Zero;
        EnumWindows((w, l) =>
        {
            uint wp; GetWindowThreadProcessId(w, out wp);
            if (wp != (uint)pid || !IsWindowVisible(w)) return true;
            h = w; return false;
        }, IntPtr.Zero);
        if (h == IntPtr.Zero) { Console.WriteLine("window not found"); return; }
        RECT r; GetClientRect(h, out r);
        int w2 = r.Right - r.Left, h2 = r.Bottom - r.Top;
        if (w2 < 10 || h2 < 10) { Console.WriteLine("bad client"); return; }
        IntPtr src = GetDC(h);
        IntPtr mem = CreateCompatibleDC(src);
        IntPtr bmp = CreateCompatibleBitmap(src, w2, h2);
        IntPtr old = SelectObject(mem, bmp);
        BitBlt(mem, 0, 0, w2, h2, src, 0, 0, 0x00CC0020);
        SelectObject(mem, old);
        using (var img = System.Drawing.Image.FromHbitmap(bmp))
        {
            img.Save(file, System.Drawing.Imaging.ImageFormat.Png);
        }
        DeleteObject(bmp);
        DeleteDC(mem);
        ReleaseDC(h, src);
        Console.WriteLine("saved " + file + " " + w2 + "x" + h2);
    }

    // PrintWindow-based capture: unlike BitBlt from the window DC, this asks the
    // client to render into our bitmap even while it is occluded by another window.
    static void CmdShotFull(string file)
    {
        IntPtr h = IntPtr.Zero;
        EnumWindows((w, l) =>
        {
            uint wp; GetWindowThreadProcessId(w, out wp);
            if (wp != (uint)pid || !IsWindowVisible(w)) return true;
            var cls = new StringBuilder(256); GetClassName(w, cls, 256);
            if (cls.ToString().StartsWith("MapleStory", StringComparison.OrdinalIgnoreCase)) { h = w; return false; }
            if (h == IntPtr.Zero) h = w;
            return true;
        }, IntPtr.Zero);
        if (h == IntPtr.Zero) { Console.WriteLine("window not found"); return; }
        RECT r; GetClientRect(h, out r);
        int w2 = r.Right - r.Left, h2 = r.Bottom - r.Top;
        if (w2 < 10 || h2 < 10) { Console.WriteLine("bad client"); return; }
        IntPtr src = GetDC(h);
        IntPtr mem = CreateCompatibleDC(src);
        IntPtr bmp = CreateCompatibleBitmap(src, w2, h2);
        IntPtr old = SelectObject(mem, bmp);
        bool ok = PrintWindow(h, mem, 3);          // PW_CLIENTONLY | PW_RENDERFULLCONTENT
        if (!ok) BitBlt(mem, 0, 0, w2, h2, src, 0, 0, 0x00CC0020);
        SelectObject(mem, old);
        using (var img = System.Drawing.Image.FromHbitmap(bmp))
        {
            img.Save(file, System.Drawing.Imaging.ImageFormat.Png);
        }
        DeleteObject(bmp);
        DeleteDC(mem);
        ReleaseDC(h, src);
        Console.WriteLine("saved " + file + " " + w2 + "x" + h2 + " printwindow=" + ok);
    }

    [DllImport("user32.dll")] static extern IntPtr GetDC(IntPtr h);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("shcore.dll")] static extern int SetProcessDpiAwareness(int value);
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] static extern uint GetDpiForWindow(IntPtr h);
    [DllImport("user32.dll")] static extern int ReleaseDC(IntPtr h, IntPtr dc);
    [DllImport("gdi32.dll")] static extern IntPtr CreateCompatibleDC(IntPtr dc);
    [DllImport("gdi32.dll")] static extern IntPtr CreateCompatibleBitmap(IntPtr dc, int w, int h);
    [DllImport("gdi32.dll")] static extern IntPtr SelectObject(IntPtr dc, IntPtr obj);
    [DllImport("gdi32.dll")] static extern bool BitBlt(IntPtr dst, int x, int y, int w, int h, IntPtr src, int sx, int sy, uint rop);
    [DllImport("gdi32.dll")] static extern bool DeleteObject(IntPtr o);
    [DllImport("gdi32.dll")] static extern bool DeleteDC(IntPtr dc);

    // ---------------------------------------------------------------------------------
    // Post a left click to the game window at client coordinates. Works even when
    // the window is (partly) off-screen, where SetCursorPos/mouse_event cannot.
    // ---------------------------------------------------------------------------------
    static void CmdPostClick(int x, int y)
    {
        IntPtr h = IntPtr.Zero;
        EnumWindows((w, l) =>
        {
            uint wp; GetWindowThreadProcessId(w, out wp);
            if (wp != (uint)pid || !IsWindowVisible(w)) return true;
            h = w; return false;
        }, IntPtr.Zero);
        if (h == IntPtr.Zero) { Console.WriteLine("window not found"); return; }
        IntPtr lp = (IntPtr)((y << 16) | (x & 0xFFFF));
        PostMessage(h, 0x0200, IntPtr.Zero, lp);
        System.Threading.Thread.Sleep(60);
        PostMessage(h, 0x0201, (IntPtr)1, lp);
        System.Threading.Thread.Sleep(70);
        PostMessage(h, 0x0202, IntPtr.Zero, lp);
        Console.WriteLine("posted click " + x + "," + y + " to " + h.ToInt64().ToString("X8"));
    }

    // ---------------------------------------------------------------------------------
    // Move the process's main window (keeps its size). Used to bring a window that
    // sits (partly) off-screen into reach of real mouse clicks.
    // ---------------------------------------------------------------------------------
    static void CmdRect()
    {
        IntPtr h = IntPtr.Zero;
        EnumWindows((w, l) =>
        {
            uint wp; GetWindowThreadProcessId(w, out wp);
            if (wp != (uint)pid || !IsWindowVisible(w)) return true;
            var cls = new StringBuilder(256); GetClassName(w, cls, 256);
            if (cls.ToString().StartsWith("MapleStory", StringComparison.OrdinalIgnoreCase)) { h = w; return false; }
            if (h == IntPtr.Zero) h = w;
            return true;
        }, IntPtr.Zero);
        if (h == IntPtr.Zero) { Console.WriteLine("window not found"); return; }
        RECT wr; GetWindowRect(h, out wr);
        RECT cr; GetClientRect(h, out cr);
        POINT p; p.X = 0; p.Y = 0; ClientToScreen(h, ref p);
        uint dpi = GetDpiForWindow(h);
        Console.WriteLine("hwnd=" + h.ToInt64().ToString("X8") + " iconic=" + IsIconic(h));
        Console.WriteLine("window " + wr.Left + "," + wr.Top + " " + (wr.Right - wr.Left) + "x" + (wr.Bottom - wr.Top));
        Console.WriteLine("client origin " + p.X + "," + p.Y + " size " + cr.Right + "x" + cr.Bottom + " dpi=" + dpi);
    }

    // Real SendInput click in client coordinates. Posted WM_LBUTTONDOWN messages are
    // ignored by parts of this client's UI, so the dialog buttons need a real mouse.
    static void CmdClick(int cx, int cy)
    {
        IntPtr h = IntPtr.Zero;
        EnumWindows((w, l) =>
        {
            uint wp; GetWindowThreadProcessId(w, out wp);
            if (wp != (uint)pid || !IsWindowVisible(w)) return true;
            var cls = new StringBuilder(256); GetClassName(w, cls, 256);
            if (cls.ToString().StartsWith("MapleStory", StringComparison.OrdinalIgnoreCase)) { h = w; return false; }
            if (h == IntPtr.Zero) h = w;
            return true;
        }, IntPtr.Zero);
        if (h == IntPtr.Zero) { Console.WriteLine("window not found"); return; }
        POINT p; p.X = cx; p.Y = cy; ClientToScreen(h, ref p);
        SetCursorPos(p.X, p.Y);
        System.Threading.Thread.Sleep(80);
        var down = new INPUTM { type = 0, dx = 0, dy = 0, mouseData = 0, dwFlags = 0x0002, time = 0, dwExtraInfo = IntPtr.Zero };
        var up = new INPUTM { type = 0, dx = 0, dy = 0, mouseData = 0, dwFlags = 0x0004, time = 0, dwExtraInfo = IntPtr.Zero };
        SendInputMouse(1, new[] { down }, Marshal.SizeOf(typeof(INPUTM)));
        System.Threading.Thread.Sleep(60);
        SendInputMouse(1, new[] { up }, Marshal.SizeOf(typeof(INPUTM)));
        System.Threading.Thread.Sleep(120);
        Console.WriteLine("clicked screen " + p.X + "," + p.Y + " (client " + cx + "," + cy + ")");
    }

    static void CmdRaiseWindow()
    {
        IntPtr h = IntPtr.Zero;
        EnumWindows((w, l) =>
        {
            uint wp; GetWindowThreadProcessId(w, out wp);
            if (wp != (uint)pid || !IsWindowVisible(w)) return true;
            var cls = new StringBuilder(256); GetClassName(w, cls, 256);
            bool isGame = cls.ToString().StartsWith("MapleStory", StringComparison.OrdinalIgnoreCase);
            if (isGame) { h = w; return false; }
            if (h == IntPtr.Zero) h = w;
            return true;
        }, IntPtr.Zero);
        if (h == IntPtr.Zero) { Console.WriteLine("window not found"); return; }
        SetWindowPos(h, (IntPtr)0, 0, 0, 0, 0, 0x0002 | 0x0001);
        System.Threading.Thread.Sleep(200);
        bool focused = ForceFocus(h);
        System.Threading.Thread.Sleep(400);
        Console.WriteLine("raised " + h.ToInt64().ToString("X8") + " focus=" + focused +
            " fg=" + (GetForegroundWindow() == h));
    }
    static void CmdMoveWindow(int x, int y)
    {
        IntPtr h = IntPtr.Zero;
        EnumWindows((w, l) =>
        {
            uint wp; GetWindowThreadProcessId(w, out wp);
            if (wp != (uint)pid || !IsWindowVisible(w)) return true;
            h = w; return false;
        }, IntPtr.Zero);
        if (h == IntPtr.Zero) { Console.WriteLine("window not found"); return; }
        SetWindowPos(h, IntPtr.Zero, x, y, 0, 0, 0x0001 | 0x0004);
        System.Threading.Thread.Sleep(400);
        RECT r; GetClientRect(h, out r);
        var p = new POINT { X = 0, Y = 0 };
        ClientToScreen(h, ref p);
        Console.WriteLine("moved; client origin now " + p.X + "," + p.Y + " size " + (r.Right - r.Left) + "x" + (r.Bottom - r.Top));
    }

    // ---------------------------------------------------------------------------------
    // Follow: list the pointers stored in a struct window, so we can walk the object
    // graph (player -> map -> mob array) without a debugger.
    // ---------------------------------------------------------------------------------
    static void CmdFollow(ulong addr, int len)
    {
        if (len <= 0 || len > 1024 * 1024) { Console.WriteLine("bad length"); return; }
        var b = new byte[len];
        if (!ReadBytes(addr, b)) { Console.WriteLine("read failed"); return; }
        for (int off = 0; off + 8 <= len; off += 8)
        {
            ulong v = BitConverter.ToUInt64(b, off);
            if (v < 0x10000 || v > 0x00007FFFFFFFFFFFUL) continue;
            Console.WriteLine(string.Format("{0:X16} +{1:X4} -> {2:X16}", addr + (ulong)off, off, v));
        }
    }

    // ---------------------------------------------------------------------------------
    // Diff: dump a window, wait while the character walks, dump again and print every
    // dword whose value changed. X and Y show up as a clean delta; pointers do not.
    // ---------------------------------------------------------------------------------
    static void CmdDiff(ulong addr, int len, int ms)
    {
        if (len <= 0 || len > 1024 * 1024) { Console.WriteLine("bad length"); return; }
        var a = new byte[len];
        if (!ReadBytes(addr, a)) { Console.WriteLine("read failed"); return; }
        Console.WriteLine("walk the character now (" + ms + " ms)...");
        System.Threading.Thread.Sleep(ms);
        var b = new byte[len];
        if (!ReadBytes(addr, b)) { Console.WriteLine("read failed"); return; }
        for (int off = 0; off + 4 <= len; off += 4)
        {
            int va = BitConverter.ToInt32(a, off), vb = BitConverter.ToInt32(b, off);
            if (va == vb) continue;
            long d = (long)vb - va;
            if (Math.Abs(d) > 3000) continue;              // pointers / timers
            Console.WriteLine(string.Format("+{0:X4}  {1} -> {2}  delta={3}", off, va, vb, d));
        }
    }

    // ---------------------------------------------------------------------------------
    // WatchInts: write N consecutive int32 values to a file every ms. The bot reads
    // this to get exact world coordinates.
    // ---------------------------------------------------------------------------------
    static void CmdWatchInts(ulong addr, int count, string file, int ms)
    {
        Console.WriteLine("watching " + count + " ints at " + addr.ToString("X16") + " -> " + file);
        var sb = new StringBuilder();
        var b = new byte[count * 4];
        while (true)
        {
            if (ReadBytes(addr, b))
            {
                sb.Length = 0;
                for (int i = 0; i < count; i++)
                {
                    if (i > 0) sb.Append(' ');
                    sb.Append(BitConverter.ToInt32(b, i * 4).ToString(CultureInfo.InvariantCulture));
                }
                try { File.WriteAllText(file, sb.ToString()); } catch { }
            }
            System.Threading.Thread.Sleep(ms);
        }
    }

    static int LowerBound(List<ulong> sorted, ulong v)
    {
        int lo = 0, hi = sorted.Count;
        while (lo < hi) { int mid = (lo + hi) / 2; if (sorted[mid] < v) lo = mid + 1; else hi = mid; }
        return lo;
    }

    // ---------------------------------------------------------------------------------
    // Reverse pointer scan: find qwords that point at (or near) the target, then keep
    // going up until a pointer sits inside a module (a static global). Prints chains.
    // ---------------------------------------------------------------------------------
    static void CmdPtrs(ulong target, int depth)
    {
        const long RANGE = 0x2000;
        const int MAX_NODES = 4000, MAX_HITS = 20000;
        if (target == 0) return;
        var modules = GetModules();
        var nodeInfo = new Dictionary<ulong, string>();
        nodeInfo[target] = "target";
        var visited = new HashSet<ulong> { target };
        var frontier = new List<ulong> { target };

        for (int lvl = 1; lvl <= depth && frontier.Count > 0; lvl++)
        {
            var sorted = new List<ulong>(frontier);
            sorted.Sort();
            var results = new List<ulong[]>();   // [addr, node, offsetSigned]
            IterateMemory((b, buf, got) =>
            {
                for (int i = 0; i + 8 <= got; i += 8)
                {
                    ulong v = BitConverter.ToUInt64(buf, i);
                    if (v < 0x10000) continue;
                    int k = LowerBound(sorted, v > (ulong)RANGE ? v - (ulong)RANGE : 0);
                    for (; k < sorted.Count && sorted[k] <= v + (ulong)RANGE; k++)
                    {
                        long off = (long)v - (long)sorted[k];
                        results.Add(new ulong[] { b + (ulong)i, sorted[k], (ulong)off });
                        if (results.Count >= MAX_HITS) return false;
                    }
                }
                return true;
            });

            Console.WriteLine("level " + lvl + ": " + results.Count + " pointer(s)");
            var next = new List<ulong>();
            foreach (var r in results)
            {
                ulong p = r[0], node = r[1];
                long off = (long)r[2];
                bool inModule = false;
                string modName = "";
                ulong modOff = 0;
                foreach (var m in modules)
                    if (p >= m.Base && p < m.Base + m.Size) { inModule = true; modName = m.Name; modOff = p - m.Base; break; }
                if (inModule)
                {
                    Console.WriteLine(string.Format("  STATIC {0}+{1:X}  ({2:X16} holds node+0x{3:X})  chain: {4}",
                        modName, modOff, p, off, nodeInfo.ContainsKey(node) ? nodeInfo[node] : node.ToString("X16")));
                }
                else if (next.Count < MAX_NODES && !visited.Contains(p))
                {
                    visited.Add(p);
                    next.Add(p);
                    nodeInfo[p] = (nodeInfo.ContainsKey(node) ? nodeInfo[node] : node.ToString("X16")) + " <- [" + p.ToString("X16") + "]+0x" + off.ToString("X");
                }
            }
            frontier = next;
            Console.WriteLine("  new nodes: " + frontier.Count);
        }
    }
}

