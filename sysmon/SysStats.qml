import Quickshell.Io
import QtQuick

// Reads /proc and /sys every 2 s. Destroyed with the window, so nothing polls while closed.
Item {
    id: stats

    property int cpu: -1
    property int memPercent: -1
    property real memUsed: 0        // GiB
    property real memTotal: 0
    property real temperature: NaN  // °C
    property var processes: []

    property var last: null         // previous tick counters, for CPU deltas

    readonly property string script: `
echo "@self $$"
head -n 1 /proc/stat
grep -E '^(MemTotal|MemAvailable):' /proc/meminfo
for d in /sys/class/hwmon/hwmon*; do
    case $(cat "$d/name") in
        k10temp|zenpower|coretemp) echo "@temp $(cat "$d/temp1_input")"; break ;;
    esac
done
echo @stat
cat /proc/[0-9]*/stat 2>/dev/null
echo @ps
ps -eww -o pid=,user:32=,args=
`

    function parse(output: string): void {
        let section = "", self = "", total = 0, idle = 0, memAll = 0, memFree = 0
        const procs = [], info = {}

        for (const line of output.split("\n")) {
            if (line === "@stat" || line === "@ps") {
                section = line
            } else if (section === "@ps") {
                const m = line.match(/^\s*(\d+)\s+(\S+)\s+(.*)$/)
                if (m) info[m[1]] = { user: m[2], args: m[3] }
            } else if (section === "@stat") {
                // "pid (name) state ppid ...": the name may contain spaces or ")"
                const m = line.match(/^(\d+) \((.*)\) (\S) (.*)$/)
                if (!m) continue
                const f = m[4].split(" ")   // f[0] is field 4 in proc_pid_stat(5)
                if (m[1] === self || f[0] === self) continue   // our own helpers
                procs.push({ pid: m[1], comm: m[2], state: m[3],
                             ticks: Number(f[10]) + Number(f[11]),
                             key: m[1] + ":" + f[18],          // survives PID reuse
                             mem: Number(f[20]) * 4096 })      // x86_64 page size
            } else if (line.startsWith("@self ")) {
                self = line.slice(6)
            } else if (line.startsWith("cpu ")) {
                // user nice system idle iowait irq softirq steal
                const v = line.trim().split(/\s+/).slice(1, 9).map(Number)
                total = v.reduce((a, b) => a + b, 0)
                idle = v[3] + v[4]
            } else if (line.startsWith("MemTotal:")) {
                memAll = parseInt(line.split(/\s+/)[1])        // KiB
            } else if (line.startsWith("MemAvailable:")) {
                memFree = parseInt(line.split(/\s+/)[1])
            } else if (line.startsWith("@temp ")) {
                temperature = Number(line.slice(6)) / 1000
            }
        }
        if (!total || !memAll)
            return

        const span = last ? total - last.total : 0
        if (span > 0)
            cpu = Math.max(0, Math.min(100, Math.round(100 * (1 - (idle - last.idle) / span))))

        const ticks = {}
        for (const p of procs) {
            ticks[p.key] = p.ticks
            const before = last?.ticks[p.key]
            p.cpu = span > 0 && before !== undefined ? 100 * (p.ticks - before) / span : 0
            p.user = info[p.pid]?.user ?? "?"
            // comm is cut at 15 characters (and NixOS wrappers start with "."),
            // so take the full name from argv[0] in those cases
            let name = p.comm
            const argv0 = info[p.pid]?.args.split(" ")[0] ?? ""
            if ((name.length === 15 || name.startsWith(".")) && argv0.startsWith("/"))
                name = argv0.split("/").pop()
            p.name = name.replace(/^\./, "").replace(/-wrapped$/, "")
        }

        last = { total, idle, ticks }
        memTotal = memAll / 1048576
        memUsed = (memAll - memFree) / 1048576
        memPercent = Math.round(100 * (memAll - memFree) / memAll)
        processes = procs
    }

    Process {
        id: reader
        command: ["sh", "-c", stats.script]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector { onStreamFinished: stats.parse(text) }
    }

    // CPU usage is a difference between two samples: take the first pair quickly...
    Timer {
        interval: 500
        repeat: true
        running: stats.cpu < 0
        triggeredOnStart: true
        onTriggered: reader.running = true
    }

    // ...then settle into the normal rate
    Timer {
        interval: 2000
        repeat: true
        running: stats.cpu >= 0
        onTriggered: reader.running = true
    }
}
