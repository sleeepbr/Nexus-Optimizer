export type Row = {
  id: string;
  label: string;
  before: string;
  after: string;
  undo: boolean;
};
export type Entry = { time: number; page: string; row: Row; status: string };
export type Journal = { path: string; records: Entry[] };
export type GPU = {
  name?: string;
  driver?: string;
  usage?: number;
  memory?: number;
};
export type Sample = {
  platform: string;
  os: string;
  cpu: string;
  mhz: number;
  load: number | null;
  total: number;
  ram: number;
  uptime: number;
  volumes: { name: string; total: number; used: number }[];
  temps: [string, number][];
  apps: [string, number][];
};
export function bytes(n?: number | null) {
  if (n == null) return "—";
  const i = Math.min(4, Math.floor(Math.log2(Math.max(1, n)) / 10));
  return (
    (n / 1024 ** i).toFixed(i ? 1 : 0) +
    " " +
    ["B", "KiB", "MiB", "GiB", "TiB"][i]
  );
}
export function select(rows: Row[], item: Row) {
  if (!item.after || item.before === item.after) return rows;
  if (rows.some((r) => r.id === item.id))
    return rows.filter((r) => r.id !== item.id);
  const prev = item.id.startsWith("power:")
    ? rows.filter((r) => !r.id.startsWith("power:"))
    : rows;
  return [...prev, item].slice(0, 200);
}
export function reverse(r: Row) {
  return { ...r, before: r.after, after: r.before };
}
export type T = (pt: string, en: string) => string;
export function title(r: Row, t: T) {
  const names: Record<string, string> = {
    game: t("Modo de Jogo", "Game Mode"),
    visual: t("Transparência", "Transparency"),
    background: t(
      "Bloquear apps UWP em segundo plano",
      "Block background UWP apps",
    ),
    services: t("Serviços automáticos parados", "Stopped automatic services"),
    "Microsoft.MicrosoftSolitaireCollection": t(
      "Jogos de cartas",
      "Card games",
    ),
    "Microsoft.BingWeather": t("Previsão do tempo", "Weather forecast"),
    "Microsoft.ZuneMusic": t("Reprodução de áudio", "Audio player"),
    "Microsoft.ZuneVideo": t("Filmes e TV", "Movies & TV"),
  };
  return names[r.id] ?? names[r.label] ?? r.label;
}
export function change(r: Row, t: T) {
  if (r.id === "protection")
    return t("Abrir painel do Windows", "Open Windows panel");
  if (r.after === "delete")
    return bytes(+r.before) + " → " + t("Excluir", "Delete");
  if (r.after === "remove")
    return t("Remover • risco moderado", "Remove • moderate risk");
  if (!r.after)
    return r.id === "services" ? r.before : t("Protegido", "Protected");
  if (r.before === r.after) return t("Atual", "Current");
  const show = (v: string) =>
    v === "unset"
      ? t("Padrão", "Default")
      : v === "1" || v.startsWith("AgAA")
        ? t("Ativo", "On")
        : v === "0" || v.startsWith("AwAA")
          ? t("Inativo", "Off")
          : v;
  return show(r.before) + " → " + show(r.after);
}
