package com.miapp.controladores;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    private static final String JDBC_URL = "jdbc:mysql://127.0.0.1:3306/proyecto?useSSL=false&serverTimezone=UTC";
    private static final String JDBC_USER = "root";      
    private static final String JDBC_PASS = "admin"; 

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String usuario = request.getParameter("usuario");
        String contrasena = request.getParameter("contrasena");

        if(usuario == null || contrasena == null || usuario.isEmpty() || contrasena.isEmpty()){
            request.setAttribute("error", "Completa todos los campos.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            try (Connection con = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASS)) {

                // Traer id_empleado además de usuario
                String sql = "SELECT id_empleado, usuario FROM usuarios WHERE usuario=? AND contrasena=?";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setString(1, usuario);
                ps.setString(2, contrasena);

                ResultSet rs = ps.executeQuery();

                if (rs.next()) {
                    // Login correcto
                    int idEmpleado = rs.getInt("id_empleado");  // <-- clave
                    String nombreUsuario = rs.getString("usuario");

                    HttpSession sesion = request.getSession();
                    sesion.setAttribute("usuario", nombreUsuario);
                    sesion.setAttribute("id_empleado", idEmpleado); // <-- agregado

                    response.sendRedirect("dashboard.jsp");
                } else {
                    request.setAttribute("error", "Usuario o contraseña incorrectos.");
                    request.getRequestDispatcher("login.jsp").forward(request, response);
                }

            }

        } catch (ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "Error: Driver JDBC no encontrado.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Error SQL: " + e.getMessage());
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
}

