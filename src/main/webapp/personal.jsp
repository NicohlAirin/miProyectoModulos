<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <title>Personal - Plataforma Empresarial</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap" rel="stylesheet">
  <script src="https://unpkg.com/lucide@latest"></script>
  <style>
    * {
      margin: 0;
      padding: 0;
      box-sizing: border-box;
      font-family: 'Inter', sans-serif;
    }

    body {
      display: flex;
      min-height: 100vh;
      background-image: url('<%=request.getContextPath()%>/imagenes/fondo_floral.jpg');
      background-size: cover;
      background-position: center;
      background-repeat: no-repeat;
      background-attachment: fixed;
    }

    aside {
      background: #f8f5f2;
      width: 250px;
      padding: 30px 20px;
      border-right: 1px solid #ddd;
    }

    aside img {
      width: 120px;
      display: block;
      margin: 0 auto 30px;
    }

    aside nav a {
      display: block;
      padding: 15px 10px;
      color: #333;
      text-decoration: none;
      border-left: 3px solid transparent;
      margin-bottom: 10px;
    }

    aside nav a.active,
    aside nav a:hover {
      background-color: #ffe5e0;
      border-left: 3px solid #fca5a5;
    }

    /* Submenú */
    .submenu {
      display: none;
      margin-left: 15px;
    }

    .submenu a {
      font-size: 14px;
      padding: 10px;
      margin: 5px 0;
      background: #fdfdfd;
      border-radius: 5px;
    }

    .submenu a:hover {
      background: #ffe5e0;
    }

    .main {
      flex: 1;
      padding: 30px;
    }

    .main h1 {
      font-size: 1.8em;
      margin-bottom: 10px;
    }

    .main p {
      margin-bottom: 20px;
    }

    table {
      width: 100%;
      border-collapse: collapse;
      background: white;
      border-radius: 10px;
      overflow: hidden;
      box-shadow: 0 4px 10px rgba(0, 0, 0, 0.1);
    }

    th, td {
      padding: 12px;
      border-bottom: 1px solid #ddd;
      text-align: left;
    }

    tr:hover {
      background-color: #f5f5f5;
      cursor: pointer;
    }

    .flecha {
      float: right;
      font-size: 18px;
      color: #888;
    }

    /* Barra de búsqueda */
    #searchInput {
      width: 100%;
      padding: 10px;
      font-size: 16px;
      border-radius: 5px;
      border: 1px solid #ccc;
      margin-bottom: 15px;
    }
  </style>
</head>
<body>

<aside>
    <img src="<%=request.getContextPath()%>/imagenes/milogo.jpg" alt="Logo" />
    <nav>
      <a href="perfil.jsp">👤 Perfil</a>
      <a href="dashboard.jsp">🪟 Paneles</a>
      <a href="documentos.jsp">📄 Documentos</a>
      
      <!-- Personal con submenú -->
      <a class="active" href="#" onclick="toggleSubmenu()">🧑 Personal ▾</a>
      <div class="submenu" id="submenuPersonal">
        <a href="personal.jsp">📋 Lista de empleados</a>
        <a href="NuevoEmpleadoServlet">➕ Nuevo empleado</a>
      </div>

      <a href="ayuda.jsp">❓ Ayuda</a>
      <a href="<%=request.getContextPath()%>/LogoutServlet">🔓 Cerrar Sesión</a>
    </nav>
</aside>

<div class="main">
  <header>
    <h1>LISTA DE EMPLEADOS</h1>
    <p>Haz clic en un empleado para ver su perfil.</p>
  </header>

  <!-- Barra de búsqueda -->
  <input type="text" id="searchInput" placeholder="Buscar por ID o Nombre">

  <table id="employeeTable">
    <thead>
      <tr>
        <th>ID</th>
        <th>Nombre Completo</th>
      </tr>
    </thead>
    <tbody>
      <%
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/proyecto", "root", "admin");
            stmt = conn.createStatement();
            rs = stmt.executeQuery("SELECT id_empleado, nombre, apellidos FROM empleados");

            while (rs.next()) {
                int id = rs.getInt("id_empleado");
                String nombre = rs.getString("nombre");
                String apellido = rs.getString("apellidos");
      %>
          <tr onclick="verEmpleado(<%=id%>)">
            <td><%=id%></td>
            <td><%=nombre%> <%=apellido%> <span class="flecha">➤</span></td>
          </tr>
      <%
            }
        } catch (Exception e) {
            out.println("<tr><td colspan='2'>Error: " + e.getMessage() + "</td></tr>");
        } finally {
            if (rs != null) try { rs.close(); } catch (Exception ignore) {}
            if (stmt != null) try { stmt.close(); } catch (Exception ignore) {}
            if (conn != null) try { conn.close(); } catch (Exception ignore) {}
        }
      %>
    </tbody>
  </table>
</div>

<script>
  lucide.createIcons();

  function verEmpleado(id) {
    window.location.href = "perfilEmpleado.jsp?id=" + id;
  }

  function toggleSubmenu() {
    const submenu = document.getElementById("submenuPersonal");
    submenu.style.display = submenu.style.display === "block" ? "none" : "block";
  }

 
  const searchInput = document.getElementById("searchInput");
  searchInput.addEventListener("keyup", function() {
    const filter = searchInput.value.toLowerCase();
    const table = document.getElementById("employeeTable");
    const tr = table.getElementsByTagName("tr");

    for (let i = 1; i < tr.length; i++) { 
      const tdId = tr[i].getElementsByTagName("td")[0];
      const tdName = tr[i].getElementsByTagName("td")[1];
      if (tdId && tdName) {
        const idText = tdId.textContent || tdId.innerText;
        const nameText = tdName.textContent || tdName.innerText;
        if (idText.toLowerCase().indexOf(filter) > -1 || nameText.toLowerCase().indexOf(filter) > -1) {
          tr[i].style.display = "";
        } else {
          tr[i].style.display = "none";
        }
      }
    }
  });
</script>

</body>
</html>

