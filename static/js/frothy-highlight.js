/* Frothy syntax highlighter for v0.1.24.
   Emits tk-* spans on <pre><code class="language-frothy"> blocks. */
(function () {
  var KW = new Set([
    "to", "with", "repeat", "while", "forever", "if", "else", "when", "unless",
    "not", "and", "or", "is", "set", "here", "as", "fn", "record", "buffer",
    "every", "after", "on", "cancel", "debounce", "falling", "rising", "changes",
    "attempt", "rescue", "true", "false", "nil",
    "save", "restore", "clear", "words", "see", "status", "mem", "events",
    "boot", "dangerous.wipe", "wipe-user"
  ]);

  function esc(s) {
    return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
  }
  function span(cls, txt) { return '<span class="' + cls + '">' + esc(txt) + "</span>"; }

  var isWord = function (c) { return /[A-Za-z0-9_.?+\-*/=<>!%@&|^~]/.test(c); };
  var isWs = function (c) { return /\s/.test(c); };

  function highlightFrothyHTML(src) {
    var out = "", i = 0, prev = null;
    while (i < src.length) {
      var c = src[i];
      if (isWs(c)) {
        var j = i;
        while (j < src.length && isWs(src[j])) j++;
        out += esc(src.slice(i, j));
        i = j;
        continue;
      }
      if (c === '"') {
        var k = i + 1;
        while (k < src.length) {
          if (src[k] === "\\" && k + 1 < src.length) { k += 2; continue; }
          if (src[k] === '"') { k += 1; break; }
          k += 1;
        }
        out += span("tk-s", src.slice(i, k));
        i = k;
        prev = "str";
        continue;
      }
      if (c === "-" && (src[i + 1] === "-" || src[i + 1] === "*")) {
        var pc = i > 0 ? src[i - 1] : " ";
        var canStart = i === 0 || pc === " " || pc === "\t" || pc === "\n" || pc === "\r" ||
          pc === "[" || pc === "(" || pc === ":" || pc === "," || pc === ";";
        if (canStart) {
          if (src[i + 1] === "-") {
            var nl = src.indexOf("\n", i);
            var ce = nl === -1 ? src.length : nl;
            out += span("tk-c", src.slice(i, ce));
            i = ce;
            prev = "cmt";
            continue;
          }
          var close = src.indexOf("*-", i + 2);
          var be = close === -1 ? src.length : close + 2;
          out += span("tk-c", src.slice(i, be));
          i = be;
          prev = "cmt";
          continue;
        }
      }
      if (c === "@" || c === "$") {
        var r = i + 1;
        while (r < src.length && /[A-Za-z0-9_.\-]/.test(src[r])) r++;
        out += span("tk-ref", src.slice(i, r));
        i = r;
        prev = "ref";
        continue;
      }
      if ("[](),;".indexOf(c) !== -1) {
        out += span("tk-p", c);
        i++;
        prev = c;
        continue;
      }
      if (c === ":") {
        out += span("tk-call", c);
        i++;
        prev = ":";
        continue;
      }
      var w = i;
      while (w < src.length && isWord(src[w]) && src[w] !== ":") w++;
      if (w === i) {
        out += span("tk-w", src[i]);
        i++;
        prev = src[i - 1];
        continue;
      }
      var tok = src.slice(i, w);
      var isCall = src[w] === ":";
      if (/^-?(0x[0-9a-fA-F_]+|0b[01_]+|\d[\d_]*)$/.test(tok)) out += span("tk-n", tok);
      else if (/^[A-Z][A-Z0-9_]+$/.test(tok)) out += span("tk-n", tok);
      else if (KW.has(tok)) out += span("tk-kw", tok);
      else if (prev === "to" || prev === "record") out += span("tk-def", tok);
      else if (isCall) out += span("tk-call", tok);
      else out += span("tk-w", tok);
      prev = tok;
      i = w;
    }
    return out;
  }

  function splitReplNote(line) {
    var inStr = false;
    for (var i = 0; i < line.length; i++) {
      var c = line[i];
      if (inStr) {
        if (c === "\\" && i + 1 < line.length) { i++; continue; }
        if (c === '"') inStr = false;
        continue;
      }
      if (c === '"') { inStr = true; continue; }
      if (c === "-" && line[i + 1] === "-" && (i === 0 || line[i - 1] === " " || line[i - 1] === "\t")) {
        var cut = i;
        while (cut > 0 && (line[cut - 1] === " " || line[cut - 1] === "\t")) cut--;
        return [line.slice(0, cut), line.slice(cut, i), line.slice(i)];
      }
    }
    return [line, "", ""];
  }

  function highlightReplHTML(src) {
    return src.split("\n").map(function (line) {
      if (line === "") return "";
      var parts = splitReplNote(line);
      var body = parts[0], gap = parts[1], note = parts[2];
      var out = "";
      if (body === "" && note !== "") {
        return esc(gap) + span("repl-note", note);
      }
      if (body.slice(0, 2) === "> ") {
        out = span("repl-ps", "> ") + '<span class="repl-in">' + highlightFrothyHTML(body.slice(2)) + "</span>";
      } else if (body.slice(0, 2) === "! ") {
        out = span("repl-bang", "! ") + span("repl-async", body.slice(2));
      } else if (body === "ok") {
        out = span("repl-ok", body);
      } else if (body.indexOf("error:") === 0) {
        out = span("repl-err", body);
      } else if (body.indexOf("notice:") === 0) {
        out = span("repl-notice", body);
      } else if (
        body === "overlay code" ||
        body === "base source code" ||
        body === "base native" ||
        body === "library code" ||
        body.indexOf("detail:") === 0 ||
        body.indexOf("note:") === 0
      ) {
        out = span("repl-meta", body);
      } else {
        out = span("repl-out", body);
      }
      if (note !== "") {
        out += esc(gap) + span("repl-note", note);
      }
      return out;
    }).join("\n");
  }

  window.highlightFrothyHTML = highlightFrothyHTML;
  window.highlightReplHTML = highlightReplHTML;

  function paint() {
    document
      .querySelectorAll("pre code.language-frothy, pre code.language-froth")
      .forEach(function (node) {
        node.innerHTML = highlightFrothyHTML(node.textContent || "");
      });
    document
      .querySelectorAll("pre code.language-repl")
      .forEach(function (node) {
        if (node.parentElement) node.parentElement.classList.add("is-repl");
        node.innerHTML = highlightReplHTML(node.textContent || "");
      });
  }
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", paint);
  } else {
    paint();
  }
})();
