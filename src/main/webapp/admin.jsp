<%@ page contentType="text/html;charset=UTF-8" import="java.util.*" %>
<% boolean logged=session.getAttribute("adminUser")!=null; List<Map<String,Object>> qs=(List<Map<String,Object>>)request.getAttribute("questions"); %>
<!doctype html>
<html>
<head>
 <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
 <title>Admin | ExamPilot</title><link rel="stylesheet" href="assets/style.css">
</head>
<body>
<nav class="topbar"><a class="brand" href="./">ExamPilot<span>.</span></a><a href="./" class="nav-link">Home</a></nav>
<% if(!logged){ %>
<main class="auth-wrap"><section class="panel auth-panel">
 <span class="eyebrow">ADMIN ACCESS</span><h1>Welcome back.</h1><p class="muted">Sign in to manage the examination portal.</p>
 <% if(request.getParameter("error")!=null){ %><div class="alert">Login failed. Check your details.</div><% } %>
 <form action="admin" method="post" class="form"><input type="hidden" name="action" value="login">
 <label>Username</label><input name="username" required><label>Password</label><input type="password" name="password" required>
 <button class="btn primary full">Sign in</button></form><p class="hint">Demo login: admin / admin123</p>
</section></main>
<% }else{ %>
<main class="dashboard">
 <div class="dash-head"><div><span class="eyebrow">ADMIN WORKSPACE</span><h1>Dashboard</h1><p class="muted">Manage questions and monitor activity.</p></div>
 <form action="admin" method="post"><input type="hidden" name="action" value="logout"><button class="btn secondary">Log out</button></form></div>
 <div class="stats">
  <div class="stat-card"><small>TOTAL QUESTIONS</small><strong><%=qs==null?0:qs.size()%></strong><span>Question bank</span></div>
  <div class="stat-card"><small>REGISTERED STUDENTS</small><strong><%=request.getAttribute("studentCount")%></strong><span>Student accounts</span></div>
  <div class="stat-card"><small>EXAMS SUBMITTED</small><strong><%=request.getAttribute("resultCount")%></strong><span>Saved results</span></div>
 </div>
 <datalist id="subjectOptions"><option value="General"><option value="Physics"><option value="Chemistry"><option value="Mathematics"><option value="Biology"><option value="Computer Science"></datalist>
 <section class="panel"><span class="eyebrow">QUESTION BANK</span><h2>Add a question</h2>
 <form action="admin" method="post" class="form"><input type="hidden" name="action" value="add">
 <label>Subject</label><input name="subject" list="subjectOptions" value="General" required>
 <label>Question</label><textarea name="question" required></textarea>
 <div class="two-col"><div><label>Option A</label><input name="a" required></div><div><label>Option B</label><input name="b" required></div><div><label>Option C</label><input name="c" required></div><div><label>Option D</label><input name="d" required></div></div>
 <label>Correct option</label><select name="correct"><option>A</option><option>B</option><option>C</option><option>D</option></select>
 <button class="btn primary">＋ Add question</button></form>
 </section>
 <section class="panel"><span class="eyebrow">LIBRARY</span><h2>Manage questions</h2>
 <% if(qs!=null)for(Map<String,Object> q:qs){ %>
 <details class="question-item"><summary><span class="q-number">Q<%=q.get("id")%></span><%=q.get("subject")%> — <%=q.get("question")%></summary>
 <form action="admin" method="post" class="form"><input type="hidden" name="action" value="update"><input type="hidden" name="id" value="<%=q.get("id")%>">
 <label>Subject</label><input name="subject" list="subjectOptions" value="<%=q.get("subject")%>" required>
 <label>Question</label><textarea name="question" required><%=q.get("question")%></textarea>
 <div class="two-col"><div><label>A</label><input name="a" value="<%=q.get("a")%>" required></div><div><label>B</label><input name="b" value="<%=q.get("b")%>" required></div><div><label>C</label><input name="c" value="<%=q.get("c")%>" required></div><div><label>D</label><input name="d" value="<%=q.get("d")%>" required></div></div>
 <label>Correct option</label><select name="correct"><% for(String op:new String[]{"A","B","C","D"}){ %><option <%=op.equals(q.get("correct"))?"selected":""%>><%=op%></option><% } %></select>
 <button class="btn primary small">Save changes</button></form>
 <form action="admin" method="post" onsubmit="return confirm('Delete this question?')"><input type="hidden" name="action" value="delete"><input type="hidden" name="id" value="<%=q.get("id")%>"><button class="btn danger small">Delete</button></form>
 </details>
 <% } %>
 </section>
</main>
<% } %>
<footer>ExamPilot · Admin workspace</footer>
</body></html>
