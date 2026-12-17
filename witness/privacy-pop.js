/* Shared privacy notice for Egor's projects. No dependencies, no network calls, Shadow DOM isolation. */
(() => {
  "use strict";
  const KEY = "egor_privacy_notice_v1";
  const script = document.currentScript;
  const mode = script?.dataset.mode === "consent" ? "consent" : "info";
  const href = script?.dataset.privacyHref || "";
  const lang = (script?.dataset.lang || document.documentElement.lang || navigator.language || "en").slice(0, 2).toLowerCase();
  const dict = {
    en: { title: "Privacy, in one line", info: "This site uses only necessary cookies or browser storage for sign-in, security and preferences. No advertising trackers.", consent: "Necessary cookies and browser storage run the site. Optional Google Analytics stays off unless you accept it.", details: "Privacy", ok: "Got it", accept: "Accept analytics", necessary: "Necessary only", close: "Close privacy notice" },
    ru: { title: "Приватность в одну строку", info: "Сайт использует только необходимые cookies или хранилище браузера для входа, безопасности и настроек. Рекламных трекеров нет.", consent: "Необходимые cookies и хранилище нужны для работы сайта. Google Analytics выключена, пока вы не согласитесь.", details: "Приватность", ok: "Понятно", accept: "Принять аналитику", necessary: "Только необходимое", close: "Закрыть уведомление о приватности" },
    es: { title: "Privacidad en una línea", info: "Este sitio usa solo cookies o almacenamiento del navegador necesarios para iniciar sesión, seguridad y preferencias. Sin rastreadores publicitarios.", consent: "Las cookies y el almacenamiento necesarios hacen funcionar el sitio. Google Analytics opcional permanece apagado salvo que lo aceptes.", details: "Privacidad", ok: "Entendido", accept: "Aceptar analítica", necessary: "Solo necesario", close: "Cerrar aviso de privacidad" },
    pt: { title: "Privacidade em uma linha", info: "Este site usa apenas cookies ou armazenamento do navegador necessários para login, segurança e preferências. Sem rastreadores de publicidade.", consent: "Cookies e armazenamento necessários fazem o site funcionar. O Google Analytics opcional fica desligado até você aceitar.", details: "Privacidade", ok: "Entendi", accept: "Aceitar analytics", necessary: "Somente necessário", close: "Fechar aviso de privacidade" },
    zh: { title: "隐私说明", info: "本站仅使用登录、安全和偏好设置所必需的 Cookie 或浏览器存储。不使用广告追踪器。", consent: "必要的 Cookie 和浏览器存储用于维持网站运行。可选的 Google Analytics 只有在你同意后才会开启。", details: "隐私", ok: "知道了", accept: "接受分析", necessary: "仅必要项", close: "关闭隐私通知" },
    ja: { title: "プライバシー要点", info: "このサイトはログイン、セキュリティ、設定に必要な Cookie またはブラウザ storage のみを使います。広告トラッカーはありません。", consent: "必須の Cookie とブラウザ storage がサイトを動かします。任意の Google Analytics は同意するまでオフです。", details: "プライバシー", ok: "了解", accept: "分析を許可", necessary: "必須のみ", close: "プライバシー通知を閉じる" },
    ko: { title: "프라이버시 요약", info: "이 사이트는 로그인, 보안, 환경 설정에 필요한 쿠키 또는 브라우저 저장소만 사용합니다. 광고 트래커는 없습니다.", consent: "필수 쿠키와 브라우저 저장소가 사이트를 작동하게 합니다. 선택적 Google Analytics는 동의하기 전까지 꺼져 있습니다.", details: "프라이버시", ok: "확인", accept: "분석 허용", necessary: "필수만", close: "프라이버시 알림 닫기" },
    tr: { title: "Tek satırda gizlilik", info: "Bu site yalnızca giriş, güvenlik ve tercihler için gerekli çerezleri veya tarayıcı depolamasını kullanır. Reklam izleyici yok.", consent: "Gerekli çerezler ve tarayıcı depolaması siteyi çalıştırır. İsteğe bağlı Google Analytics, kabul edene kadar kapalı kalır.", details: "Gizlilik", ok: "Anladım", accept: "Analitiği kabul et", necessary: "Yalnızca gerekli", close: "Gizlilik bildirimini kapat" },
    de: { title: "Datenschutz in einem Satz", info: "Diese Website verwendet nur notwendige Cookies oder Browser-Speicher für Login, Sicherheit und Einstellungen. Keine Werbetracker.", consent: "Notwendige Cookies und Browser-Speicher betreiben die Website. Optionale Google Analytics bleibt ohne Zustimmung aus.", details: "Datenschutz", ok: "Verstanden", accept: "Analytics akzeptieren", necessary: "Nur notwendige", close: "Datenschutzhinweis schließen" },
    fr: { title: "Confidentialité en une ligne", info: "Ce site utilise uniquement les cookies ou le stockage navigateur nécessaires à la connexion, la sécurité et les préférences. Aucun tracker publicitaire.", consent: "Les cookies et le stockage nécessaires font fonctionner le site. Google Analytics optionnel reste désactivé sans accord.", details: "Confidentialité", ok: "Compris", accept: "Accepter analytics", necessary: "Nécessaire seulement", close: "Fermer l'avis de confidentialité" },
    vi: { title: "Quyền riêng tư gọn trong một dòng", info: "Trang này chỉ dùng cookie hoặc bộ nhớ trình duyệt cần thiết cho đăng nhập, bảo mật và tùy chọn. Không có trình theo dõi quảng cáo.", consent: "Cookie và bộ nhớ cần thiết giúp trang hoạt động. Google Analytics tùy chọn sẽ tắt cho đến khi bạn chấp nhận.", details: "Quyền riêng tư", ok: "Đã hiểu", accept: "Chấp nhận analytics", necessary: "Chỉ mục cần thiết", close: "Đóng thông báo quyền riêng tư" },
  };
  const t = dict[lang] || dict.en;
  const read = () => { try { const v = JSON.parse(localStorage.getItem(KEY) || "null"); return v && v.v === 1 ? v : null; } catch { return null; } };
  const write = (choice) => {
    const value = { v: 1, mode, choice, at: Date.now() };
    try { localStorage.setItem(KEY, JSON.stringify(value)); } catch {}
    window.dispatchEvent(new CustomEvent("egor:privacy-choice", { detail: value }));
    return value;
  };
  window.egorPrivacy = {
    key: KEY,
    read,
    accept: () => write("accept"),
    necessary: () => write(mode === "consent" ? "necessary" : "ack"),
    open: () => { try { localStorage.removeItem(KEY); } catch {} render(); },
  };
  if (read()) return;

  function render() {
    if (read() || document.getElementById("egor-privacy-pop")) return;
    const host = document.createElement("div");
    host.id = "egor-privacy-pop";
    host.style.cssText = "position:fixed;z-index:2147483000;right:max(14px,env(safe-area-inset-right));bottom:max(14px,env(safe-area-inset-bottom));width:min(360px,calc(100vw - 28px));font-family:ui-sans-serif,system-ui,-apple-system,BlinkMacSystemFont,'Segoe UI',sans-serif";
    const root = host.attachShadow({ mode: "open" });
    const close = (choice) => { write(choice); host.remove(); };
    root.innerHTML = `
      <style>
        :host{all:initial}.card{box-sizing:border-box;width:100%;border:1px solid #34373b;border-radius:14px;background:#0e0f10;color:#f7f7f2;box-shadow:0 18px 55px rgba(0,0,0,.34);padding:16px;font:14px/1.45 ui-sans-serif,system-ui,-apple-system,BlinkMacSystemFont,'Segoe UI',sans-serif}.eyebrow{display:flex;align-items:center;justify-content:space-between;gap:12px;margin-bottom:7px;font:700 10px/1 ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;letter-spacing:.14em;text-transform:uppercase;color:#a6aaa1}.x{flex:0 0 auto;border:0;background:transparent;color:#a6aaa1;font:20px/1 ui-sans-serif,system-ui,sans-serif;padding:2px 4px;cursor:pointer}.x:hover,.x:focus-visible{color:#fff}.title{margin:0 0 6px;font-size:16px;line-height:1.22;font-weight:700;letter-spacing:-.015em}.body{margin:0;color:#c9ccc4;font-size:13px;line-height:1.5}.actions{display:flex;align-items:center;gap:8px;margin-top:14px;flex-wrap:wrap}.btn{appearance:none;border-radius:9px;padding:9px 12px;font:700 12px/1 ui-sans-serif,system-ui,sans-serif;letter-spacing:.01em;cursor:pointer;text-decoration:none;border:1px solid transparent}.primary{background:#f7f7f2;color:#0e0f10;border-color:#f7f7f2}.primary:hover,.primary:focus-visible{background:#fff}.ghost{background:transparent;color:#f7f7f2;border-color:#4a4e52}.ghost:hover,.ghost:focus-visible{border-color:#f7f7f2}.link{margin-left:auto;color:#a6aaa1;font-size:12px;text-decoration:underline;text-underline-offset:3px}.link:hover,.link:focus-visible{color:#fff}@media (max-width:420px){.card{padding:14px}.actions{align-items:stretch}.btn{flex:1 1 auto;text-align:center}.link{flex-basis:100%;margin-left:0}}
      </style>
      <section class="card" role="dialog" aria-modal="false" aria-labelledby="egor-privacy-title">
        <div class="eyebrow"><span>privacy</span><button class="x" type="button" aria-label="${t.close}">×</button></div>
        <h2 class="title" id="egor-privacy-title">${t.title}</h2>
        <p class="body">${mode === "consent" ? t.consent : t.info}</p>
        <div class="actions"></div>
      </section>`;
    const actions = root.querySelector(".actions");
    const button = (cls, text, fn) => { const b = document.createElement("button"); b.type = "button"; b.className = `btn ${cls}`; b.textContent = text; b.addEventListener("click", fn); actions.append(b); return b; };
    if (mode === "consent") {
      button("primary", t.accept, () => close("accept"));
      button("ghost", t.necessary, () => close("necessary"));
    } else {
      button("primary", t.ok, () => close("ack"));
    }
    if (href) {
      const a = document.createElement("a"); a.className = "link"; a.href = href; a.textContent = t.details; actions.append(a);
    }
    root.querySelector(".x").addEventListener("click", () => close(mode === "consent" ? "necessary" : "ack"));
    host.addEventListener("keydown", (e) => { if (e.key === "Escape") close(mode === "consent" ? "necessary" : "ack"); });
    document.documentElement.append(host);
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", render, { once: true });
  else render();
})();
