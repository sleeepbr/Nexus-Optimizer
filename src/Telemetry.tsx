import { Cpu, MemoryStick, Monitor, HardDrive } from "lucide-react";
import { bytes, type T, type GPU, type Sample } from "./model";
export function Telemetry({
  samples,
  gpu,
  t,
}: {
  samples: Sample[];
  gpu: GPU[];
  t: T;
}) {
  const s = samples.at(-1),
    g = gpu.at(-1),
    d = s?.volumes[0];
  const missing = t("Indisponível", "Unavailable");
  const metrics = [
    {
      name: "CPU",
      icon: Cpu,
      data: samples.map((x) => x.load),
      detail: s?.mhz ? s.mhz + " MHz" : missing,
    },
    {
      name: "GPU",
      icon: Monitor,
      data: gpu.map((x) => x.usage),
      detail: "VRAM · " + (g?.memory == null ? missing : bytes(g.memory)),
    },
    {
      name: "RAM",
      icon: MemoryStick,
      data: samples.map((x) => (100 * x.ram) / x.total),
      detail: bytes(s?.ram) + " / " + bytes(s?.total),
    },
    {
      name: t("Disco", "Disk"),
      icon: HardDrive,
      data: samples.map((x) =>
        x.volumes[0] ? (100 * x.volumes[0].used) / x.volumes[0].total : null,
      ),
      detail: d ? d.name + " · " + bytes(d.total) : missing,
    },
  ];
  return (
    <>
      <div className="metrics">
        {metrics.map(({ name, icon: Icon, data, detail }, i) => {
          const val = data.at(-1);
          return (
            <article
              key={name}
              title={
                i === 1
                  ? t(
                      "Windows • motor mais ocupado entre as GPUs. VRAM dedicada em uso, somada.",
                      "Windows • busiest engine across GPUs. Total dedicated memory in use.",
                    )
                  : detail
              }
            >
              <div className="flex items-center gap-2">
                <Icon size={17} />
                {name}
              </div>
              <strong>{val == null ? "—" : Math.round(val) + "%"}</strong>
              <svg
                viewBox="0 0 200 48"
                preserveAspectRatio="none"
                className="chart"
                aria-label={name}
              >
                {[12, 24, 36].map((y) => (
                  <path
                    key={y}
                    d={"M0 " + y + "H200"}
                    stroke="currentColor"
                    opacity=".11"
                  />
                ))}
                <path
                  fill="none"
                  stroke="var(--accent)"
                  strokeWidth="2"
                  d={data
                    .map((v, j) =>
                      v == null
                        ? ""
                        : (data[j - 1] == null ? "M" : "L") +
                          (199 - (data.length - j - 1) * 5) +
                          " " +
                          (46 - 0.44 * Math.min(100, v)),
                    )
                    .join(" ")}
                />
                {val != null && (
                  <circle
                    cx="198"
                    cy={46 - 0.44 * Math.min(100, val)}
                    r="2"
                    fill="var(--accent)"
                  />
                )}
              </svg>
              <small>{val == null ? missing : detail}</small>
            </article>
          );
        })}
      </div>
      <div className="details">
        <article>
          <h2>{t("Sistema", "System")}</h2>
          {Object.entries({
            OS: s?.os,
            CPU: s?.cpu,
            GPU: g?.name,
            Driver: g?.driver,
            VRAM: g?.memory != null ? bytes(g.memory) : null,
            [t("Tempo ativo", "Uptime")]: s
              ? Math.floor(s.uptime / 3600) +
                " h " +
                (Math.floor(s.uptime / 60) % 60) +
                " min"
              : null,
          }).map(([k, v]) => (
            <div className="line" key={k}>
              <small>{k}</small>
              {v || missing}
            </div>
          ))}
        </article>
        <article>
          <h2>{t("Armazenamento", "Storage")}</h2>
          {s?.volumes.map((x) => (
            <div key={x.name}>
              <div className="line">
                {x.name}
                <small>
                  {bytes(x.used)} / {bytes(x.total)}
                </small>
              </div>
              <progress max={x.total} value={x.used} />
            </div>
          ))}
          <h2>{t("Temperaturas", "Temperatures")}</h2>
          {s?.temps.length ? (
            s.temps.map(([k, v], i) => (
              <div className="line" key={i}>
                {k}
                <b>{v.toFixed(1)} °C</b>
              </div>
            ))
          ) : (
            <small>{missing}</small>
          )}
        </article>
      </div>
    </>
  );
}
