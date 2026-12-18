package com.exam;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
public final class DBConnection {
 private DBConnection(){}
 public static Connection getConnection() throws SQLException {
  try {
   Class.forName("com.mysql.cj.jdbc.Driver");
  } catch (ClassNotFoundException e) {
   throw new SQLException("MySQL JDBC driver not found.", e);
  }
  String url=System.getenv().getOrDefault("DB_URL","jdbc:mysql://localhost:3306/online_exam?useSSL=false&serverTimezone=UTC");
  String user=System.getenv().getOrDefault("DB_USER","root");
  String pass=System.getenv().getOrDefault("DB_PASSWORD","Shravani@123");
  return DriverManager.getConnection(url,user,pass);
 }
}