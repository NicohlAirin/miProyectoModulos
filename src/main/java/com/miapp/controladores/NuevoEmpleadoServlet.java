package com.miapp.controladores;

import com.miapp.modelos.Cargo;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.sql.*;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/NuevoEmpleadoServlet")
public class NuevoEmpleadoServlet extends HttpServlet {

    // Generador de contraseña seguro
    private String generarContrasena(int longitud) {
        String chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789@#$%";
        SecureRandom random = new SecureRandom();
        StringBuilder sb = new StringBuilder(longitud);
        for (int i = 0; i < longitud; i++) {
            sb.append(chars.charAt(random.nextInt(chars.length())));
        }
        return sb.toString();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Carga lista de cargos y la pasa al JSP
        try (Connection conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/proyecto?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
                "root",
                "admin")) {

            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery("SELECT id_cargo, nombre_cargo FROM cargo");

            List<Cargo> listaCargos = new ArrayList<>();
            while (rs.next()) {
                listaCargos.add(new Cargo(rs.getInt("id_cargo"), rs.getString("nombre_cargo")));
            }

            request.setAttribute("listaCargos", listaCargos);

            // Forward al JSP (si vienen parámetros success/user/pass estarán en request.getParameter())
            request.getRequestDispatcher("/nuevoEmpleado.jsp").forward(request, response);

        } catch (SQLException e) {
    System.out.println("SQLState: " + e.getSQLState());
    System.out.println("Error Code: " + e.getErrorCode());
    e.printStackTrace();
    request.setAttribute("error", "Error SQL: " + e.getMessage());
    request.getRequestDispatcher("/nuevoEmpleado.jsp").forward(request, response);
}

    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8"); // asegurar encoding

        String nombre = request.getParameter("nombre");
        String apellidos = request.getParameter("apellidos");
        String identificacion = request.getParameter("identificacion");
        String contacto = request.getParameter("telefono");
        String contactoEmergencia = request.getParameter("contacto_emergencia");
        String correo = request.getParameter("correo");
        String genero = request.getParameter("genero");
        String ciudad = request.getParameter("ciudad");
        String direccion = request.getParameter("direccion");
        int idCargo = Integer.parseInt(request.getParameter("id_cargo"));
        LocalDate fechaIngreso = LocalDate.now();

        // Generar contraseña (si también mandas desde formulario, podrías respetarla)
        String contrasena = request.getParameter("password");
        if (contrasena == null || contrasena.trim().isEmpty()) {
            contrasena = generarContrasena(8);
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
            request.setAttribute("error", "No se encontró el driver de MySQL: " + e.getMessage());
            request.getRequestDispatcher("/nuevoEmpleado.jsp").forward(request, response);
            return;
        }

        try (Connection conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/proyecto?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
                "root",
                "admin")) {

            conn.setAutoCommit(false); // iniciar transacción

            String sqlEmpleado = "INSERT INTO empleados " +
                    "(nombre, apellidos, identificacion, telefono, contacto_emergencia, correo, genero, ciudad, direccion, id_cargo, fecha_ingreso, contrasena) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

            int idEmpleado = -1;
            try (PreparedStatement ps = conn.prepareStatement(sqlEmpleado, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, nombre);
                ps.setString(2, apellidos);
                ps.setString(3, identificacion);
                ps.setString(4, contacto);
                ps.setString(5, contactoEmergencia);
                ps.setString(6, correo);
                ps.setString(7, genero);
                ps.setString(8, ciudad);
                ps.setString(9, direccion);
                ps.setInt(10, idCargo);
                ps.setDate(11, Date.valueOf(fechaIngreso));
                ps.setString(12, contrasena);

                int rows = ps.executeUpdate();
                System.out.println("Inserted into empleados, rows: " + rows);
                if (rows == 0) {
                    conn.rollback();
                    request.setAttribute("error", "No se pudo insertar el registro en empleados.");
                    request.getRequestDispatcher("/nuevoEmpleado.jsp").forward(request, response);
                    return;
                }

                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        idEmpleado = generatedKeys.getInt(1);
                    }
                }
            }

            if (idEmpleado == -1) {
                conn.rollback();
                request.setAttribute("error", "No se pudo obtener el ID del nuevo empleado.");
                request.getRequestDispatcher("/nuevoEmpleado.jsp").forward(request, response);
                return;
            }

            System.out.println("idEmpleado generado: " + idEmpleado);

            // Insertar en tabla usuarios
            String sqlUsuario = "INSERT INTO usuarios (usuario, contrasena, id_empleado) VALUES (?, ?, ?)";
            try (PreparedStatement psUser = conn.prepareStatement(sqlUsuario)) {
                psUser.setString(1, identificacion);
                psUser.setString(2, contrasena);
                psUser.setInt(3, idEmpleado);

                int rowsUser = psUser.executeUpdate();
                System.out.println("Inserted into usuarios, rows: " + rowsUser);
            }

            conn.commit(); // confirmar ambas inserciones
            System.out.println("Transacción confirmada.");

            // Redirigir al servlet GET (así doGet carga listaCargos y forwardea al JSP manteniendo los parámetros)
            String ctx = request.getContextPath();
            String url = ctx + "/NuevoEmpleadoServlet?success=true"
                    + "&user=" + URLEncoder.encode(identificacion, StandardCharsets.UTF_8)
                    + "&pass=" + URLEncoder.encode(contrasena, StandardCharsets.UTF_8);

            response.sendRedirect(url);
            return;

        } catch (SQLException e) {
            e.printStackTrace();
            // rollback si ocurrió en try-with-resources no es posible aquí; la excepción ya ocurrió
            request.setAttribute("error", "Error SQL: " + e.getMessage());
            request.getRequestDispatcher("/nuevoEmpleado.jsp").forward(request, response);
        }
    }
}
