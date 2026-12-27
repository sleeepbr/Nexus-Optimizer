import { useState, useEffect } from "react";
import { createRoot } from "react-dom/client";
import { invoke, isTauri } from "@tauri-apps/api/core";
import {
  LayoutDashboard,
  Brush,
  Gamepad2,
  PanelsTopLeft,
  PackageMinus,
  Rocket,
  Activity,
  History,
  ScrollText,
  Settings,
  Info,
  ShieldCheck,
  RefreshCw,
  ArrowRight,
  Undo2,
  Download,
  X,
} from "lucide-react";
import {
  bytes,
  select,
  reverse,
  title,
  change,
  type Row,
  type Entry,
  type Journal,
  type Sample,
  type GPU,
} from "./model";
import { Telemetry } from "./Telemetry";
import "./style.css";

const call = <T,>(
  action: string,
  page = "",
  rows: Row[] = [],
  restore: number | null = null,
) => invoke<T>("request", { action, page, rows, restore });
const initial = {
  en: false,
  light: false,
  notify: true,
  monitor: true,
  interval: 5,
};
const prefs = (): typeof initial => ({
  ...initial,
  ...JSON.parse(localStorage.getItem("settings") || "{}"),
});
type Plan = { page: string; rows: Row[]; restore: number | null };
function App() {
  const [cfg, set] = useState(prefs),
    [page, go] = useState("home"),
    [dry, simulate] = useState(true);
  const [samples, feed] = useState<Sample[]>([]),
    [gpu, graphics] = useState<GPU[]>([]);
  const [rows, list] = useState<Row[]>([]),
    [chosen, choose] = useState<Row[]>([]),
    [plan, review] = useState<Plan | null>(null);
  const [journal, save] = useState<Journal>({ records: [], path: "" }),
    [error, fail] = useState(""),
    [notice, say] = useState("");
  const [busy, lock] = useState(false),
    [loading, wait] = useState(false),
    [revision, reload] = useState(0);
  const t = (pt: string, en: string) => (cfg.en ? en : pt);
  const s = samples.at(-1),
    win = s?.platform === "windows",
    supported = win || s?.platform === "nobara";
  const nav = [
    ["home", LayoutDashboard, t("Visão geral", "Dashboard")],
    ["clean", Brush, t("Limpeza", "System Cleaner")],
    ["gaming", Gamepad2, t("Jogos", "Gaming Optimization")],
    ["windows", PanelsTopLeft, "Windows"],
    ["apps", PackageMinus, "Debloat"],
    ["startup", Rocket, t("Inicialização", "Startup Manager")],
    ["hardware", Activity, "Hardware"],
    ["backup", History, t("Backups", "Backup & Restore")],
    ["logs", ScrollText, t("Atividade", "Activity Logs")],
    ["settings", Settings, t("Preferências", "Settings")],
    ["about", Info, t("Sobre", "About")],
  ] as const;
  const tools = ["clean", "gaming", "windows", "apps", "startup"].includes(
    page,
  );
  const live = ["home", "hardware", "gaming", "windows"].includes(page);
  useEffect(() => {
    localStorage.setItem("settings", JSON.stringify(cfg));
    document.documentElement.lang = cfg.en ? "en-US" : "pt-BR";
  }, [cfg]);
  useEffect(() => {
    if (!isTauri()) return;
    let stopped = false,
      timer: number;
    async function poll() {
      try {
        const x = await invoke<Sample>("sample", {
          processes: page === "gaming" || page === "windows",
        });
        if (!stopped) feed((a) => [...a.slice(-39), x]);
      } catch (e) {
        fail(String(e));
      }
      if (!stopped && live && cfg.monitor)
        timer = window.setTimeout(poll, cfg.interval * 1000);
    }
    poll();
    return () => {
      stopped = true;
      clearTimeout(timer);
    };
  }, [page, cfg.monitor, cfg.interval, revision]);
  useEffect(() => {
    if (!supported || !live) return;
    let stopped = false,
      timer: number;
    async function poll() {
      const g = await call<GPU>("graphics").catch(() => ({}));
      if (!stopped) {
        graphics((a) => [...a.slice(-39), g]);
        if (cfg.monitor)
          timer = window.setTimeout(poll, Math.max(20, cfg.interval) * 1000);
      }
    }
    poll();
    return () => {
      stopped = true;
      clearTimeout(timer);
    };
  }, [supported, live, cfg.monitor, cfg.interval, revision]);
  useEffect(() => {
    if (isTauri())
      call<Journal>("history")
        .then(save)
        .catch((e) => fail(String(e)));
  }, [revision]);
  useEffect(() => {
    list([]);
    choose([]);
    wait(tools);
    if (!tools) return;
    let stopped = false;
    call<Row[]>("inventory", page)
      .then((x) => {
        if (!stopped) list(x);
      })
      .catch((e) => {
        if (!stopped) fail(String(e));
      })
      .finally(() => {
        if (!stopped) wait(false);
      });
    return () => {
      stopped = true;
    };
  }, [page, revision]);
  async function execute(p: Plan) {
    lock(true);
    fail("");
    say("");
    try {
      save(
        await call<Journal>(
          dry ? "simulate" : "confirm",
          p.page,
          p.rows,
          p.restore,
        ),
      );
      if (cfg.notify)
        say(
          dry
            ? t("Simulação concluída", "Simulation complete")
            : t("Concluído", "Completed") +
                (p.page === "clean"
                  ? " · " +
                    size(p.rows) +
                    " " +
                    t("em arquivos removidos", "in deleted files")
                  : ""),
        );
    } catch (e) {
      fail(String(e));
    } finally {
      lock(false);
      review(null);
      reload((x) => x + 1);
    }
  }
  function size(a: Row[]) {
    return bytes(a.reduce((n, r) => n + Number(r.before), 0));
  }
  function history(entries: Entry[]) {
    return entries.length ? (
      entries.map((e) => (
        <div className="line" key={journal.records.indexOf(e)}>
          <div className="grow">
            <b>{title(e.row, t)}</b>
            <small>
              {new Date(e.time).toLocaleString(cfg.en ? "en-US" : "pt-BR")} ·{" "}
              {e.page} · {e.status}
            </small>
            <small>{change(e.row, t)}</small>
            {page !== "home" && (
              <small>
                {e.row.label} · {e.row.before} → {e.row.after}
              </small>
            )}
          </div>
          {page === "backup" && (
            <button
              onClick={() =>
                review({
                  page: e.page,
                  rows: [reverse(e.row)],
                  restore: journal.records.indexOf(e),
                })
              }
            >
              <Undo2 size={15} />
              {t("Restaurar", "Restore")}
            </button>
          )}
        </div>
      ))
    ) : (
      <small>{t("Nenhum registro", "No entries")}</small>
    );
  }
  const logs = journal.records.slice().reverse();
  const descriptions: Record<string, string> = {
    clean: t(
      "Arquivos com mais de 7 dias. Os tamanhos são lógicos. Até 200 itens por vez.",
      "Files older than 7 days. Logical sizes. Up to 200 items per batch.",
    ),
    apps: t(
      "Pacotes Appx do usuário. Remover pode apagar dados locais. Demais pacotes protegidos por padrão.",
      "User Appx packages. Removal may erase local data. Other packages are protected by default.",
    ),
    startup: t(
      "Entradas Run do usuário. Alterações valem no próximo login.",
      "User Run entries. Changes apply at next sign-in.",
    ),
    gaming: t(
      "Escolha um plano de energia. Alto desempenho pode elevar o consumo e a temperatura.",
      "Choose a power plan. High performance can increase power use and temperature.",
    ),
    windows: t(
      "Revise serviços parados no Visualizador de Eventos. Alguns param normalmente. Bloquear apps pode atrasar notificações.",
      "Review stopped services in Event Viewer. Some stop normally. Blocking apps can delay notifications.",
    ),
  };
  return (
    <div className={"shell " + (cfg.light ? "light" : "")}>
      <aside inert={!!plan}>
        <div className="brand">
          <img src="/mark.svg" width="40" />
          <div>
            NEXUS<small>OPTIMIZER</small>
          </div>
        </div>
        {nav.map(([id, Icon, label]) => {
          if (
            (!win && ["windows", "apps", "startup"].includes(id)) ||
            (!supported && ["gaming", "clean"].includes(id))
          )
            return null;
          return (
            <button
              key={id}
              title={label}
              className={page === id ? "active" : ""}
              onClick={() => {
                go(id);
                fail("");
                say("");
              }}
            >
              <Icon size={18} />
              <span>{label}</span>
            </button>
          );
        })}
        <small className="version">v2.0.0</small>
      </aside>
      <main inert={!!plan}>
        <header>
          <div>
            <small className="eyebrow">
              NEXUS / {s?.platform.toUpperCase() || "DESKTOP"}
            </small>
            <h1>{nav.find((x) => x[0] === page)?.[2]}</h1>
          </div>
          <button
            title={t("Atualizar", "Refresh")}
            onClick={() => reload((x) => x + 1)}
          >
            <RefreshCw size={16} />
          </button>
          <button
            className={dry ? "safe" : "warn"}
            title={t(
              "A simulação grava só o histórico",
              "Simulation writes history only",
            )}
            onClick={() => simulate(!dry)}
          >
            <ShieldCheck size={16} />
            {dry
              ? t("Simulação", "Dry run")
              : t("Aplicar mudanças", "Live changes")}
          </button>
        </header>
        {!isTauri() && (
          <p>
            {t(
              "Abra pelo Tauri para acessar o sistema.",
              "Open via Tauri for system access.",
            )}
          </p>
        )}
        {s && !supported && (
          <p>
            {t(
              "Sistema sem suporte • somente leitura",
              "Unsupported system • read only",
            )}
          </p>
        )}
        {(error || notice) && (
          <button
            role="status"
            className={error ? "warn" : "safe"}
            onClick={() => {
              fail("");
              say("");
            }}
          >
            {error || notice}
            <X size={16} />
          </button>
        )}
        {["home", "hardware"].includes(page) && (
          <>
            <div className="line">
              <h2>{t("Recursos", "Resources")}</h2>
              <small className="status">
                {cfg.monitor && s
                  ? t("Monitorando", "Monitoring") + " · " + cfg.interval + " s"
                  : t("Pausado", "Paused")}
              </small>
            </div>
            <Telemetry samples={samples} gpu={gpu} t={t} />
          </>
        )}
        {page === "home" && (
          <article>
            <h2>{t("Atividade recente", "Recent activity")}</h2>
            {history(logs.slice(0, 3))}
          </article>
        )}
        {tools && (
          <article>
            <p>{descriptions[page]}</p>
            {page === "gaming" && (
              <p>
                {s && s.total < 12 * 1024 ** 3
                  ? t(
                      "Memória limitada. Revise apps abertos antes de jogar.",
                      "Limited RAM. Review open apps before gaming.",
                    )
                  : t(
                      "Confira o driver da GPU antes de alterar o plano.",
                      "Check the GPU driver before switching plans.",
                    )}{" "}
                {gpu.at(-1)?.name} {gpu.at(-1)?.driver}
              </p>
            )}
            {loading ? (
              <p>{t("Analisando…", "Scanning…")}</p>
            ) : (
              <>
                {page === "clean" && (
                  <div className="line">
                    {size(rows)}
                    {["tmp", "cache"].map((group) => (
                      <button
                        key={group}
                        onClick={() =>
                          choose(
                            rows
                              .filter((r) => r.id.startsWith(group + ":"))
                              .slice(0, 200),
                          )
                        }
                      >
                        {group} ·{" "}
                        {size(rows.filter((r) => r.id.startsWith(group + ":")))}
                      </button>
                    ))}
                  </div>
                )}
                <div className="inventory">
                  {rows.length === 0 && (
                    <small>
                      {t("Nenhum item encontrado", "No items found")}
                    </small>
                  )}
                  {rows.map((r) => (
                    <label key={r.id} className="line">
                      <input
                        type="checkbox"
                        checked={chosen.includes(r)}
                        disabled={!r.after || r.after === r.before}
                        onChange={() => choose(select(chosen, r))}
                      />
                      <div className="grow">
                        {title(r, t)}
                        {title(r, t) !== r.label && <small>{r.label}</small>}
                      </div>
                      <small>{change(r, t)}</small>
                    </label>
                  ))}
                </div>
                <div className="line">
                  <button onClick={() => choose([])}>
                    {t("Limpar seleção", "Clear selection")}
                  </button>
                  <button
                    className="primary"
                    disabled={!chosen.length}
                    onClick={() =>
                      review({ page, rows: chosen, restore: null })
                    }
                  >
                    {t("Revisar", "Review")} · {chosen.length}{" "}
                    {page === "clean" && size(chosen)}
                    <ArrowRight size={16} />
                  </button>
                </div>
              </>
            )}
          </article>
        )}
        {["gaming", "windows"].includes(page) && (
          <article>
            <h2>{t("Processos por memória", "Processes by memory")}</h2>
            {s?.apps.map(([name, n], i) => (
              <div key={i} className="line">
                {name}
                <small>{bytes(n)}</small>
              </div>
            ))}
          </article>
        )}
        {["logs", "backup"].includes(page) && (
          <article>
            <small>{journal.path}</small>
            {page === "logs" && (
              <button
                onClick={() =>
                  call<string>("export")
                    .then(say)
                    .catch((e) => fail(String(e)))
                }
              >
                <Download size={16} />{" "}
                {t("Exportar para Downloads", "Export to Downloads")} JSON
              </button>
            )}
            {page === "backup" && win && (
              <>
                <p>
                  {t(
                    "Crie pontos manualmente na Proteção do Sistema, se habilitada. O Windows pode solicitar elevação.",
                    "Create points manually in System Protection if enabled. Windows may request elevation.",
                  )}
                </p>
                <button
                  onClick={() =>
                    call<Row[]>("inventory", "protection")
                      .then((items) =>
                        items.length
                          ? review({
                              page: "protection",
                              rows: items,
                              restore: null,
                            })
                          : fail(t("Indisponível", "Unavailable")),
                      )
                      .catch((e) => fail(String(e)))
                  }
                >
                  {t("Abrir Proteção do Sistema", "Open System Protection")}
                </button>
              </>
            )}
            {history(
              page === "logs"
                ? logs
                : logs.filter(
                    (e) =>
                      e.row.undo &&
                      e.status === "ok" &&
                      (win ||
                        (s?.platform === "nobara" && e.page === "gaming")),
                  ),
            )}
          </article>
        )}
        {page === "settings" && (
          <article>
            {(["en", "light", "notify", "monitor"] as const).map((k, i) => (
              <label className="line" key={k}>
                {
                  [
                    "English (US) / Português (BR)",
                    t("Tema claro", "Light theme"),
                    t("Notificações", "Notifications"),
                    t("Monitoramento automático", "Auto monitoring"),
                  ][i]
                }
                <input
                  type="checkbox"
                  checked={cfg[k]}
                  onChange={() => set({ ...cfg, [k]: !cfg[k] })}
                />
              </label>
            ))}
            <label className="line">
              {t(
                "Intervalo • GPU a partir de 20 s",
                "Interval • GPU minimum 20 s",
              )}
              <select
                value={cfg.interval}
                onChange={(e) => set({ ...cfg, interval: +e.target.value })}
              >
                {[2, 5, 10, 30, 60].map((n) => (
                  <option key={n} value={n}>
                    {n} s
                  </option>
                ))}
              </select>
            </label>
          </article>
        )}
        {page === "about" && (
          <article>
            <h2>Nexus Optimizer 2.0.0</h2>
            <p>
              sleepbr · Tauri 2 · Rust · React · TypeScript · Vite · Tailwind
              CSS · Lucide · sysinfo
            </p>
            <a
              target="_blank"
              rel="noreferrer"
              href="https://github.com/sleeepbr/nobara-optimizer"
            >
              GitHub / sleeepbr
            </a>
            <p>
              {t(
                "Licença original não declarada.",
                "Original license unspecified.",
              )}
            </p>
          </article>
        )}
      </main>
      {plan && (
        <div className="overlay">
          <article role="dialog" aria-modal="true">
            <h2>
              {dry
                ? t("Simular sem aplicar", "Simulate only")
                : t("Confirmar mudanças", "Confirm changes")}
            </h2>
            {plan.rows.map((r) => (
              <div key={r.id} className="review">
                {title(r, t)}
                <small>
                  {r.label} · {r.before} → {r.after}
                </small>
                {change(r, t)} ·{" "}
                {r.undo
                  ? t("Reversível", "Reversible")
                  : t("Irreversível", "Irreversible")}
              </div>
            ))}
            <div className="line">
              <button disabled={busy} onClick={() => review(null)}>
                {t("Cancelar", "Cancel")}
              </button>
              <button
                disabled={busy}
                className="primary"
                onClick={() => execute(plan)}
              >
                {busy
                  ? "…"
                  : dry
                    ? t("Simular", "Simulate")
                    : t("Confirmar e aplicar", "Confirm and apply")}
              </button>
            </div>
          </article>
        </div>
      )}
    </div>
  );
}
createRoot(document.getElementById("root")!).render(<App />);
