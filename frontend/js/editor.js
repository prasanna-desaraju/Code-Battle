let editor;

require.config({
  paths: {
    vs: "https://cdnjs.cloudflare.com/ajax/libs/monaco-editor/0.45.0/min/vs",
  },
});

// Create custom theme
require(["vs/editor/editor.main"], () => {
  // Define custom dark theme
  monaco.editor.defineTheme("codePlatformDark", {
    base: "vs-dark",
    inherit: true,
    rules: [
      { token: "comment", foreground: "6A9955" },
      { token: "string", foreground: "CE9178" },
      { token: "number", foreground: "B5CEA8" },
      { token: "keyword", foreground: "569CD6" },
      { token: "function", foreground: "DCDCAA" },
    ],
    colors: {
      "editor.background": "#0f1419",
      "editor.foreground": "#e0e0e0",
      "editor.lineNumbersColor": "#666",
      "editor.lineHighlightBackground": "#1a1a2e",
      "editorCursor.foreground": "#667eea",
      "editor.selectionBackground": "#264f78",
      "editor.wordHighlightBackground": "#264f78",
    },
  });

  // Create editor instance
  editor = monaco.editor.create(
    document.getElementById("editor"),
    {
      value: "// Select a problem to start coding",
      language: "python",
      theme: "codePlatformDark",
      automaticLayout: true,
      fontSize: 14,
      fontFamily: "'Fira Code', 'Courier New', monospace",
      tabSize: 2,
      wordWrap: "on",
      minimap: { enabled: false },
      scrollBeyondLastLine: false,
      bracketPairColorization: { enabled: true },
      "bracketPairColorization.independentColorPoolPerBracketType": true,
    }
  );

  // Set Monaco loading complete
  window.editorReady = true;
});

// Set editor code with language
function setEditorCode(code, language) {
  if (!editor) return;
  const model = editor.getModel();
  if (model) {
    monaco.editor.setModelLanguage(model, getMonacoLanguage(language));
  }
  editor.setValue(code);
}

// Get editor code
function getEditorCode() {
  return editor ? editor.getValue() : "";
}

// Map languages to Monaco language IDs
function getMonacoLanguage(lang) {
  const languageMap = {
    python: "python",
    java: "java",
    javascript: "javascript",
    js: "javascript",
    cpp: "cpp",
    c: "c",
    csharp: "csharp",
    cs: "csharp",
    ruby: "ruby",
    go: "go",
    rust: "rust",
  };
  return languageMap[lang] || "python";
}
