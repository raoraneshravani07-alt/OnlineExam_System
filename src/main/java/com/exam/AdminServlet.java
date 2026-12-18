package com.exam;
import jakarta.servlet.*;import jakarta.servlet.annotation.*;import jakarta.servlet.http.*;import java.io.*;import java.sql.*;import java.util.*;
@WebServlet("/admin")
public class AdminServlet extends HttpServlet {
 private boolean ok(HttpServletRequest r){return r.getSession().getAttribute("adminUser")!=null;}
 protected void doGet(HttpServletRequest r,HttpServletResponse s)throws ServletException,IOException{
  if(!ok(r)){r.getRequestDispatcher("/admin.jsp").forward(r,s);return;}
  List<Map<String,Object>> qs=new ArrayList<>();int students=0,results=0;
  try(Connection c=DBConnection.getConnection();Statement st=c.createStatement()){
   try(ResultSet x=st.executeQuery("SELECT * FROM questions ORDER BY id DESC")){while(x.next()){Map<String,Object> q=new HashMap<>();q.put("id",x.getInt("id"));q.put("subject",x.getString("subject"));q.put("question",x.getString("question_text"));q.put("a",x.getString("option_a"));q.put("b",x.getString("option_b"));q.put("c",x.getString("option_c"));q.put("d",x.getString("option_d"));q.put("correct",x.getString("correct_option"));qs.add(q);}}
   try(ResultSet x=st.executeQuery("SELECT COUNT(*) FROM students")){if(x.next())students=x.getInt(1);}
   try(ResultSet x=st.executeQuery("SELECT COUNT(*) FROM results")){if(x.next())results=x.getInt(1);}
  }catch(SQLException e){throw new ServletException("Database error loading admin page. Check MySQL settings.",e);}
  r.setAttribute("questions",qs);r.setAttribute("studentCount",students);r.setAttribute("resultCount",results);r.getRequestDispatcher("/admin.jsp").forward(r,s);
 }
 protected void doPost(HttpServletRequest r,HttpServletResponse s)throws ServletException,IOException{
  r.setCharacterEncoding("UTF-8");String a=r.getParameter("action");
  try(Connection c=DBConnection.getConnection()){
   if("login".equals(a)){try(PreparedStatement p=c.prepareStatement("SELECT id FROM admins WHERE username=? AND password_hash=?")){p.setString(1,r.getParameter("username"));p.setString(2,PasswordUtil.sha256(r.getParameter("password")));try(ResultSet x=p.executeQuery()){if(x.next()){r.getSession(true).setAttribute("adminUser",r.getParameter("username"));s.sendRedirect(r.getContextPath()+"/admin");}else s.sendRedirect(r.getContextPath()+"/admin.jsp?error=login");}}return;}
   if("logout".equals(a)){HttpSession h=r.getSession(false);if(h!=null)h.removeAttribute("adminUser");s.sendRedirect(r.getContextPath()+"/");return;}
   if(!ok(r)){s.sendError(401);return;}
   if("add".equals(a)||"update".equals(a)){
    String correct=r.getParameter("correct");if(correct==null||!correct.matches("(?i)[ABCD]"))throw new ServletException("Correct answer must be A, B, C or D.");
     String subject=r.getParameter("subject");subject=subject==null||subject.isBlank()?"General":subject.trim();
     String sql="add".equals(a)?"INSERT INTO questions(subject,question_text,option_a,option_b,option_c,option_d,correct_option) VALUES(?,?,?,?,?,?,?)":"UPDATE questions SET subject=?,question_text=?,option_a=?,option_b=?,option_c=?,option_d=?,correct_option=? WHERE id=?";
     try(PreparedStatement p=c.prepareStatement(sql)){p.setString(1,subject);p.setString(2,r.getParameter("question"));p.setString(3,r.getParameter("a"));p.setString(4,r.getParameter("b"));p.setString(5,r.getParameter("c"));p.setString(6,r.getParameter("d"));p.setString(7,correct.toUpperCase());if("update".equals(a))p.setInt(8,Integer.parseInt(r.getParameter("id")));p.executeUpdate();}
   }else if("delete".equals(a)){try(PreparedStatement p=c.prepareStatement("DELETE FROM questions WHERE id=?")){p.setInt(1,Integer.parseInt(r.getParameter("id")));p.executeUpdate();}}
   s.sendRedirect(r.getContextPath()+"/admin");
  }catch(SQLException e){throw new ServletException("Admin database operation failed.",e);}
 }
}