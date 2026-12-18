<%@ page contentType="text/html;charset=UTF-8" import="java.util.*" %>
<% List<Map<String,Object>> qs=(List<Map<String,Object>>)request.getAttribute("questions"); List<String> subjects=(List<String>)request.getAttribute("subjects"); String selected=(String)request.getAttribute("subject"); %>
<!doctype html><html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Take exam</title><link rel="stylesheet" href="assets/style.css"></head><body>
<nav class="topbar"><a class="brand" href="./">ExamPilot<span>.</span></a><span class="nav-note">ASSESSMENT IN PROGRESS</span></nav>
<main class="exam-wrap">
<div class="dash-head"><div><span class="eyebrow">STUDENT ASSESSMENT</span><h1>Good luck, <%=session.getAttribute("studentName")%>.</h1><p class="muted">Select a subject, then choose one answer for each question.</p></div></div>
<% if(selected==null){ %>
 <section class="panel"><span class="eyebrow">CHOOSE SUBJECT</span><h2>Select an exam</h2>
 <% if(subjects==null||subjects.isEmpty()){ %><p class="muted">No subjects available. Ask the administrator to add questions.</p><% }else{ %>
 <form action="exam" method="get" class="form"><label>Subject</label><select name="subject" required><% for(String subject:subjects){ %><option value="<%=subject%>"><%=subject%></option><% } %></select><button class="btn primary">Start exam →</button></form>
 <% } %></section>
<% }else if(qs==null||qs.isEmpty()){ %>
 <section class="panel">No <strong><%=selected%></strong> questions available. Choose another subject or ask the administrator to add questions.</section>
<% }else{ %>
 <section class="panel"><span class="eyebrow">SUBJECT</span><h2><%=selected%></h2></section>
 <form action="exam" method="post"><input type="hidden" name="subject" value="<%=selected%>">
 <% int n=1;for(Map<String,Object> q:qs){ %><section class="panel exam-question"><div class="question-meta"><span class="q-number">QUESTION <%=n++%></span><span class="muted">1 mark</span></div><h2><%=q.get("question")%></h2><div class="options"><% for(String op:new String[]{"A","B","C","D"}){String v=(String)q.get(op.toLowerCase()); %><label class="option"><input type="radio" name="answer_<%=q.get("id")%>" value="<%=op%>"><span class="option-letter"><%=op%></span><%=v%></label><% } %></div></section><% } %>
 <div class="submit-row"><span class="muted"><%=qs.size()%> questions</span><button class="btn primary" onclick="return confirm('Submit your exam?')">Submit exam →</button></div></form>
<% } %>
</main><footer>ExamPilot · Do your best</footer></body></html>