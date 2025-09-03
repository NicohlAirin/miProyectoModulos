package com.miapp.controladores;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.Date;

@WebServlet("/SubirDocumentoServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024, // 1 MB
    maxFileSize = 250L * 1024 * 1024, // 250 MB
    maxRequestSize = 260L * 1024 * 1024 // 260 MB
)
public class SubirDocumentoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String mensajeStatus = "";
        try {
            // Obtener archivo y nombre personalizado
            Part archivo = request.getPart("fileInput");
            String nombreArchivo = archivo.getSubmittedFileName();
            String nombrePersonalizado = request.getParameter("mensaje");

            // Carpeta uploads dentro del proyecto
            String uploadPath = request.getServletContext().getRealPath("") + File.separator + "uploads";
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) uploadDir.mkdir();

            String rutaArchivo = uploadPath + File.separator + nombreArchivo;
            archivo.write(rutaArchivo);

            Class.forName("com.mysql.cj.jdbc.Driver");
try (Connection con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/proyecto?useSSL=false&allowPublicKeyRetrieval=true",
        "root", "admin")) {
    
                String sql = "INSERT INTO documentos (nombre_documento, ruta, id_empleado, fecha_subida) VALUES (?, ?, ?, ?)";
                PreparedStatement ps = con.prepareStatement(sql);

                String nombreFinal = (nombrePersonalizado != null && !nombrePersonalizado.isEmpty())
                        ? nombrePersonalizado
                        : nombreArchivo;

                ps.setString(1, nombreFinal);
                ps.setString(2, "uploads/" + nombreArchivo);

                // Suponiendo que la sesión tiene id_empleado
                Integer idEmpleado = (Integer) request.getSession().getAttribute("id_empleado");
                if (idEmpleado == null) {
                    throw new ServletException("Sesión expirada o id_empleado no encontrado");
                }
                ps.setInt(3, idEmpleado);

                String fecha = new SimpleDateFormat("yyyy-MM-dd").format(new Date());
                ps.setString(4, fecha);

                ps.executeUpdate();
            }

            mensajeStatus = "¡Archivo subido correctamente!";
        } catch (Exception e) {
            mensajeStatus = "Error al subir archivo: " + e.getMessage();
            e.printStackTrace();
        }

        // Redirigir al JSP con mensaje
        request.setAttribute("mensajeStatus", mensajeStatus);
        request.getRequestDispatcher("subirDocumentos.jsp").forward(request, response);
    }
}
