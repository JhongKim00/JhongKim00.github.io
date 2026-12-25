// Publications 페이지: 유형·연도·키워드 필터와 BibTeX 복사. 필터 상태는 주소(?type=IJ&year=2026&q=RIS)에 남는다.
(function () {
  const form = document.getElementById("filter"), q = form.elements.q, year = form.elements.year;
  const clear = form.querySelector("[type=reset]"), status = form.querySelector(".status");
  const types = [...form.querySelectorAll("[data-t]")];
  const norm = s => s.normalize("NFKC").toLowerCase().replace(/[‐-―−]/g, "-").replace(/\s+/g, " ");
  let type = "";

  const sections = [...document.querySelectorAll("section[data-type]")].map(el => {
    const count = el.querySelector(".count"), heading = norm(el.querySelector("h2").firstChild.data);
    const groups = [...el.querySelectorAll("[data-year]")].map(g => ({
      el: g, year: g.dataset.year,
      items: [...g.querySelectorAll("li")].map(li => {
        const parts = [...li.querySelectorAll(".no,.title,.authors,.venue,.award")].map(n => n.textContent);
        return { el: li, text: norm(parts.join(" ") + " " + heading) };
      })
    }));
    return { el, type: el.dataset.type, count, label: count.textContent, groups,
             total: groups.reduce((n, g) => n + g.items.length, 0) };
  });
  const total = sections.reduce((n, s) => n + s.total, 0);
  const years = [...new Set(sections.flatMap(s => s.groups.map(g => g.year)))].sort().reverse();
  years.forEach(y => year.add(new Option(y, y)));

  function apply() {
    const words = norm(q.value).trim().split(" ").filter(Boolean);
    let shown = 0;
    for (const s of sections) {
      let n = 0;
      for (const g of s.groups) {
        const open = (!type || s.type === type) && (!year.value || g.year === year.value);
        let m = 0;
        for (const it of g.items) {
          const hit = open && words.every(w => it.text.includes(w));
          it.el.hidden = !hit;
          if (hit) m++;
        }
        g.el.hidden = !m;
        n += m;
      }
      s.el.hidden = !n;
      s.count.textContent = n === s.total ? s.label : n + " of " + s.total;
      shown += n;
    }
    types.forEach(b => b.setAttribute("aria-pressed", String(b.dataset.t === type)));
    const active = type || year.value || words.length;
    clear.hidden = !active;
    status.textContent = !active ? "" : shown ? shown + " of " + total + " shown" : "No matching publications. Try another keyword or clear the filters.";
    const p = new URLSearchParams();
    if (type) p.set("type", type);
    if (year.value) p.set("year", year.value);
    if (q.value.trim()) p.set("q", q.value.trim());
    history.replaceState(null, "", location.pathname + (p.size || String(p) ? "?" + p : "") + (active ? "" : location.hash));
  }

  const init = new URLSearchParams(location.search);
  if (types.some(b => b.dataset.t === init.get("type"))) type = init.get("type");
  if (years.includes(init.get("year"))) year.value = init.get("year");
  q.value = init.get("q") || "";

  types.forEach(b => b.addEventListener("click", () => { type = b.dataset.t; apply(); }));
  q.addEventListener("input", apply);
  year.addEventListener("change", apply);
  form.addEventListener("submit", e => e.preventDefault());
  form.addEventListener("reset", e => { e.preventDefault(); type = ""; year.value = ""; q.value = ""; apply(); q.focus(); });
  document.getElementById("toc").hidden = true;
  form.hidden = false;
  apply();

  async function copy(text) {
    try { await navigator.clipboard.writeText(text); return true; } catch (e) { /* 구형 브라우저용 대체 */ }
    const t = document.createElement("textarea");
    t.value = text; t.style.position = "fixed"; t.style.opacity = "0";
    document.body.append(t); t.select();
    const ok = document.execCommand("copy");
    t.remove();
    return ok;
  }
  document.querySelectorAll("[data-bib]").forEach(b => {
    b.hidden = false;
    b.addEventListener("click", async () => {
      const ok = await copy(b.dataset.bib);
      b.textContent = ok ? "Copied" : "Copy failed";
      b.focus();
      clearTimeout(b.timer);
      b.timer = setTimeout(() => { b.textContent = "BibTeX"; }, 1600);
    });
  });
})();
