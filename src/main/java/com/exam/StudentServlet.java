package com.exam;
import jakarta.servlet.*;import jakarta.servlet.annotation.*;import jakarta.servlet.http.*;import java.io.*;import java.sql.*;
@WebServlet("/student")
public class StudentServlet extends HttpServlet {
 protected void doPost(HttpServletRequest r,HttpServletResponse s)throws ServletException,IOException{
  r.setCharacterEncoding("UTF-8");String a=r.getParameter("action");
  try(Connection c=DBConnection.getConnection()){
   if("register".equals(a)){
    String n=r.getParameter("name"),e=r.getParameter("email"),pw=r.getParameter("password");
    if(n==null||n.isBlank()||e==null||pw==null||pw.length()<6){s.sendRedirect(r.getContextPath()+"/student.jsp?error=validation");return;}
    try(PreparedStatement p=c.prepareStatement("INSERT INTO students(name,email,password_hash) VALUES(?,?,?)")){p.setString(1,n.trim());p.setString(2,e.trim().toLowerCase());p.setString(3,PasswordUtil.sha256(pw));p.executeUpdate();}
    s.sendRedirect(r.getContextPath()+"/student.jsp?registered=1");return;
   }
   if("login".equals(a)){
    try(PreparedStatement p=c.prepareStatement("SELECT id,name FROM students WHERE email=? AND password_hash=?")){p.setString(1,r.getParameter("email").trim().toLowerCase());p.setString(2,PasswordUtil.sha256(r.getParameter("password")));try(ResultSet x=p.executeQuery()){if(x.next()){HttpSession h=r.getSession(true);h.setAttribute("studentId",x.getInt("id"));h.setAttribute("studentName",x.getString("name"));s.sendRedirect(r.getContextPath()+"/exam");}else s.sendRedirect(r.getContextPath()+"/student.jsp?error=login");}}return;
   }
   if("logout".equals(a)){HttpSession h=r.getSession(false);if(h!=null){h.removeAttribute("studentId");h.removeAttribute("studentName");h.removeAttribute("score");h.removeAttribute("total");h.removeAttribute("review");}s.sendRedirect(r.getContextPath()+"/");return;}
   s.sendError(400);
  }catch(SQLIntegrityConstraintViolationException e){s.sendRedirect(r.getContextPath()+"/student.jsp?error=duplicate");}
   catch(SQLException e){throw new ServletException("Student database operation failed.",e);}
 }
}