package com.exam;
import jakarta.servlet.*;import jakarta.servlet.annotation.*;import jakarta.servlet.http.*;import java.io.*;import java.sql.*;import java.util.*;
@WebServlet("/exam")
public class ExamServlet extends HttpServlet {
 protected void doGet(HttpServletRequest r,HttpServletResponse s)throws ServletException,IOException{
  if(r.getSession().getAttribute("studentId")==null){s.sendRedirect(r.getContextPath()+"/student.jsp");return;}
  String subject=r.getParameter("subject");
  List<Map<String,Object>> qs=new ArrayList<>();
  try(Connection c=DBConnection.getConnection()){
   if(subject==null||subject.isBlank()){
    List<String> subjects=new ArrayList<>();
    try(Statement st=c.createStatement();ResultSet x=st.executeQuery("SELECT DISTINCT subject FROM questions WHERE subject IS NOT NULL AND TRIM(subject)<>'' ORDER BY subject")){
     while(x.next())subjects.add(x.getString("subject"));
    }
    r.setAttribute("subjects",subjects);
    r.setAttribute("questions",qs);
    r.getRequestDispatcher("/exam.jsp").forward(r,s);
    return;
   }
   subject=subject.trim();
   try(PreparedStatement p=c.prepareStatement("SELECT id,question_text,option_a,option_b,option_c,option_d FROM questions WHERE subject=? ORDER BY id")){p.setString(1,subject);try(ResultSet x=p.executeQuery()){while(x.next()){Map<String,Object> q=new HashMap<>();q.put("id",x.getInt("id"));q.put("question",x.getString("question_text"));q.put("a",x.getString("option_a"));q.put("b",x.getString("option_b"));q.put("c",x.getString("option_c"));q.put("d",x.getString("option_d"));qs.add(q);}}}
   r.setAttribute("subject",subject);
  }catch(SQLException e){throw new ServletException("Could not load exam questions.",e);}
  r.setAttribute("questions",qs);r.getRequestDispatcher("/exam.jsp").forward(r,s);
 }
 protected void doPost(HttpServletRequest r,HttpServletResponse s)throws ServletException,IOException{
  HttpSession h=r.getSession(false);if(h==null||h.getAttribute("studentId")==null){s.sendRedirect(r.getContextPath()+"/student.jsp");return;}
  String subject=r.getParameter("subject");if(subject==null||subject.isBlank()){s.sendRedirect(r.getContextPath()+"/exam");return;}subject=subject.trim();
  int sid=(Integer)h.getAttribute("studentId"),score=0,total=0;List<String[]> review=new ArrayList<>();
  try(Connection c=DBConnection.getConnection()){
   c.setAutoCommit(false);
   try(PreparedStatement p=c.prepareStatement("SELECT id,question_text,correct_option FROM questions WHERE subject=? ORDER BY id")){p.setString(1,subject);try(ResultSet x=p.executeQuery()){while(x.next()){total++;String chosen=r.getParameter("answer_"+x.getInt("id")),correct=x.getString("correct_option");boolean right=chosen!=null&&chosen.equalsIgnoreCase(correct);if(right)score++;review.add(new String[]{x.getString("question_text"),chosen==null?"Not answered":chosen.toUpperCase(),correct,right?"Correct":"Incorrect"});}}
   }
   if(total==0){c.rollback();s.sendRedirect(r.getContextPath()+"/exam?empty=1");return;}
   try(PreparedStatement p=c.prepareStatement("INSERT INTO results(student_id,score,total_questions,percentage,subject) VALUES(?,?,?,?,?)")){p.setInt(1,sid);p.setInt(2,score);p.setInt(3,total);p.setBigDecimal(4,java.math.BigDecimal.valueOf(score*100.0/total));p.setString(5,subject);p.executeUpdate();}
   c.commit();h.setAttribute("score",score);h.setAttribute("total",total);h.setAttribute("review",review);h.setAttribute("subject",subject);s.sendRedirect(r.getContextPath()+"/result.jsp");
  }catch(SQLException e){throw new ServletException("Could not submit exam.",e);}
 }
}