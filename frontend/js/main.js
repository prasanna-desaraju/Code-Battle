let currentProblem = null;
let allProblems = [];

const problemsList = document.getElementById("problems-list");
const titleEl = document.getElementById("problem-title");
const descriptionEl = document.getElementById("problem-description");
const testCasesEl = document.getElementById("test-cases");
const outputEl = document.getElementById("output");
const statusBox = document.getElementById("status-box");
const statsBox = document.getElementById("stats-box");
const languageSelect = document.getElementById("language");
const customInput = document.getElementById("custom-input");
const searchInput = document.getElementById("search-problems");

// Load all problems
async function loadProblems() {
  try {
    const response = await apiGet("/api/problems");
    // Backend returns { "problems": [...] }
    allProblems = response.problems || response || [];
    renderProblemsList(allProblems);
  } catch (error) {
    console.error("Failed to load problems:", error);
    problemsList.innerHTML = '<li style="color: #ff6b6b;">Error loading problems</li>';
  }
}

// Render problems list
function renderProblemsList(problems) {
  problemsList.innerHTML = "";
  problems.forEach((p) => {
    const li = document.createElement("li");
    li.innerHTML = `
      <span class="problem-title">${p.title}</span>
      <span class="badge ${p.difficulty}">${p.difficulty}</span>
    `;
    li.onclick = () => loadProblem(p.id, li);
    problemsList.appendChild(li);
  });
}

// Search problems
searchInput.oninput = (e) => {
  const query = e.target.value.toLowerCase();
  const filtered = allProblems.filter((p) =>
    p.title.toLowerCase().includes(query)
  );
  renderProblemsList(filtered);
};

// Load a single problem
async function loadProblem(id, liElement) {
  try {
    const response = await apiGet(`/api/problems/${id}`);
    // Backend returns { "problem": {...} }
    const problem = response.problem || response || {};
    currentProblem = problem;

    // Update active state
    document.querySelectorAll(".problems-list li").forEach((el) => {
      el.classList.remove("active");
    });
    if (liElement) liElement.classList.add("active");

    // Update title and description
    titleEl.innerText = problem.title || "Problem";
    descriptionEl.innerHTML = `
      <p>${problem.description || "No description available"}</p>
      <div style="margin-top: 12px; color: #999; font-size: 12px;">
        <strong>Difficulty:</strong> ${problem.difficulty || "N/A"}<br />
        <strong>Time Limit:</strong> ${problem.time_limit || "N/A"}ms<br />
        <strong>Memory Limit:</strong> ${problem.memory_limit || "N/A"}KB
      </div>
    `;

    // Display test cases (TestCases from backend)
    displayTestCases(problem.TestCases || []);

    // Set editor code
    const lang = languageSelect.value;
    const starterCode = problem.starter_code?.[lang] || "// Your code here";
    setEditorCode(starterCode, lang);

    // Clear previous results
    statusBox.innerHTML = "";
    outputEl.innerText = "No output";
    statsBox.innerHTML = "";
    customInput.value = "";
  } catch (error) {
    console.error("Failed to load problem:", error);
    descriptionEl.innerHTML = '<p style="color: #ff6b6b;">Error loading problem</p>';
  }
}

// Display test cases
function displayTestCases(testCases) {
  testCasesEl.innerHTML = "<h3>Sample Test Cases</h3>";
  if (!testCases || testCases.length === 0) {
    testCasesEl.innerHTML += '<p style="color: #999;">No sample test cases available</p>';
    return;
  }
  testCases.slice(0, 2).forEach((tc, idx) => {
    const div = document.createElement("div");
    div.className = "test-case";
    div.innerHTML = `
      <div class="test-case-label">Example ${idx + 1}:</div>
      <div><strong>Input:</strong> <pre>${tc.Input || tc.input || ""}</pre></div>
      <div><strong>Output:</strong> <pre>${tc.ExpectedOutput || tc.expected_output || ""}</pre></div>
    `;
    testCasesEl.appendChild(div);
  });
}

// Language change
languageSelect.onchange = () => {
  if (!currentProblem) return;
  const starterCode = currentProblem.starter_code?.[languageSelect.value] || "// Your code here";
  setEditorCode(starterCode, languageSelect.value);
};

// Run code
document.getElementById("run-btn").onclick = async () => {
  if (!currentProblem) {
    alert("Please select a problem first");
    return;
  }

  statusBox.innerHTML = '<div class="status-box status-pending">Running...</div>';
  outputEl.innerText = "Running...";

  try {
    const languageId = getLanguageId(languageSelect.value);
    const res = await apiPost("/api/run", {
      problem_id: currentProblem.id || currentProblem.ID,
      language_id: languageId,
      source_code: getEditorCode(),
    });

    // Backend returns: { all_passed, total_tests, passed_tests, test_results }
    if (res.all_passed) {
      statusBox.innerHTML = '<div class="status-box status-accepted">✓ Status: Accepted</div>';
    } else {
      statusBox.innerHTML = '<div class="status-box status-rejected">✗ Status: Failed</div>';
    }

    // Display results
    const results = res.test_results || [];
    if (results.length > 0) {
      const firstResult = results[0];
      outputEl.innerText = firstResult.stdout || firstResult.stderr || "No output";
    }

    const totalTime = results.reduce((sum, r) => sum + (r.time || 0), 0);
    const maxMemory = Math.max(...results.map(r => r.memory || 0), 0);
    statsBox.innerHTML = `Passed: ${res.passed_tests}/${res.total_tests} | Time: ${(totalTime * 1000).toFixed(1)}ms | Memory: ${maxMemory}KB`;
  } catch (error) {
    console.error("Run error:", error);
    statusBox.innerHTML = '<div class="status-box status-rejected">✗ Error</div>';
    outputEl.innerText = "Error: " + error.message;
  }
};

// Submit code
document.getElementById("submit-btn").onclick = async () => {
  if (!currentProblem) {
    alert("Please select a problem first");
    return;
  }

  statusBox.innerHTML = '<div class="status-box status-pending">Submitting...</div>';
  outputEl.innerText = "Submitting...";

  try {
    const languageId = getLanguageId(languageSelect.value);
    const res = await apiPost("/api/submit", {
      problem_id: currentProblem.id || currentProblem.ID,
      language_id: languageId,
      source_code: getEditorCode(),
    });

    // Backend returns: { all_passed, total_tests, passed_tests, test_results }
    const isAccepted = res.all_passed === true;

    if (isAccepted) {
      statusBox.innerHTML = '<div class="status-box status-accepted">✓ Status: Accepted</div>';
    } else {
      statusBox.innerHTML = `<div class="status-box status-rejected">✗ Status: Failed</div>`;
    }

    const passed = res.passed_tests || 0;
    const total = res.total_tests || 1;
    outputEl.innerText = `${passed}/${total} Test Cases Passed`;

    const results = res.test_results || [];
    const totalTime = results.reduce((sum, r) => sum + (r.time || 0), 0);
    const maxMemory = Math.max(...results.map(r => r.memory || 0), 0);
    statsBox.innerHTML = `Time: ${(totalTime * 1000).toFixed(1)}ms | Memory: ${maxMemory}KB`;
  } catch (error) {
    console.error("Submit error:", error);
    statusBox.innerHTML = '<div class="status-box status-rejected">✗ Error</div>';
    outputEl.innerText = "Error: " + error.message;
  }
};

// Map language names to Judge0 language IDs
function getLanguageId(language) {
  const languageMap = {
    python: 71,        // Python 3.8.1
    java: 62,          // Java OpenJDK 13
    javascript: 63,    // JavaScript Node.js 12
    js: 63,
    cpp: 54,           // C++ GCC 9.2
    c: 50,             // C GCC 9.2
    csharp: 51,        // C# Mono 6.6
    go: 60,            // Go 1.13
    rust: 73,          // Rust 1.40
    ruby: 72,          // Ruby 2.7
    php: 68,           // PHP 7.4
    bash: 46,          // Bash 5.0
    typescript: 74,    // TypeScript 3.7
  };
  return languageMap[language.toLowerCase()] || 71; // Default to Python
}

// Initialize
loadProblems();
