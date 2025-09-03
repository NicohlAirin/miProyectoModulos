<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.miapp.modelos.Cargo" %>
<%
  // Si no hay listaCargos y no viene success en parámetros, redirigimos al servlet para cargar la lista
  if (request.getAttribute("listaCargos") == null && request.getParameter("success") == null) {
      response.sendRedirect(request.getContextPath() + "/NuevoEmpleadoServlet");
      return;
  }
%>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <title>Registro de Empleado</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap" rel="stylesheet">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Inter', sans-serif; }
    body {
      display: flex; min-height: 100vh;
      background-image: url('<%=request.getContextPath()%>/imagenes/Fondo_rosa_salmon.jpg');
      background-size: cover; background-position: center; background-repeat: no-repeat;
      background-attachment: fixed; color: #333;
    }
    aside {
      background: #f8f5f2; width: 250px; padding: 30px 20px; border-right: 1px solid #ddd;
    }
    aside img { width: 120px; display: block; margin: 0 auto 30px; }
    aside nav a {
      display: block; padding: 15px 10px; color: #333; text-decoration: none;
      border-left: 3px solid transparent; margin-bottom: 10px;
    }
    aside nav a.active, aside nav a:hover { background-color: #ffe5e0; border-left: 3px solid #fca5a5; }
    .submenu { display: none; margin-left: 15px; }
    .submenu a { font-size: 14px; padding: 10px; margin: 5px 0; background: #fdfdfd; border-radius: 5px; }
    .submenu a:hover { background: #ffe5e0; }
    main { flex: 1; padding: 30px; }
    form {
      background: #fff; border-radius: 10px; padding: 30px;
      box-shadow: 0 4px 10px rgba(0,0,0,0.1); max-width: 900px; margin: auto;
    }
    h1 { font-size: 28px; margin-bottom: 10px; }
    p { margin-bottom: 20px; }
    .form-group { display: flex; flex-wrap: wrap; gap: 20px; }
    .form-control { display: flex; flex-direction: column; flex: 1 1 45%; }
    label { font-size: 14px; margin-bottom: 5px; }
    input[type="text"], input[type="email"], select {
      padding: 10px; border: 1px solid #ccc; border-radius: 20px; background-color: #f6f6f6;
    }
    button {
      margin-top: 30px; padding: 12px 30px; border: none; border-radius: 25px;
      background-color: #fa9079; color: white; font-size: 16px; cursor: pointer; transition: 0.3s;
    }
    button:hover { background-color: #e57862; }
  </style>
</head>
<body>

<aside>
  <img src="<%=request.getContextPath()%>/imagenes/milogo.jpg" alt="Logo" />
  <nav>
    <a href="perfil.jsp">👤 Perfil</a>
    <a href="dashboard.jsp">🪟 Paneles</a>
    <a href="documentos.jsp">📄 Documentos</a>
    <a class="active" href="#" onclick="toggleSubmenu()">🧑 Personal ▾</a>
    <div class="submenu" id="submenuPersonal">
      <a href="personal.jsp">📋 Lista de empleados</a>
      <a href="<%=request.getContextPath()%>/NuevoEmpleadoServlet">➕ Nuevo empleado</a>
    </div>
    <a href="ayuda.jsp">❓ Ayuda</a>
    <a href="<%=request.getContextPath()%>/LogoutServlet">🔓 Cerrar Sesión</a>
  </nav>
</aside>

<main>
  <h1>NUEVO EMPLEADO</h1>
  <p>¡Ingresa los datos del nuevo empleado!</p>

<% 
  
  String success = request.getParameter("success");
  String user = request.getParameter("user");
  String pass = request.getParameter("pass");
  if ("true".equals(success)) { 
%>
  <div style="background:#d4edda;color:#155724;padding:10px;border-radius:8px;margin-bottom:15px;">
    ✅ ¡Empleado registrado con éxito!<br/>
    <% if (user != null && !user.isEmpty()) { %>
      👤 Usuario: <strong><%= user %></strong><br/>
    <% } %>
    <% if (pass != null && !pass.isEmpty()) { %>
      🔑 Contraseña: <strong><%= pass %></strong>
    <% } %>
  </div>
<% } %>

  <% if (request.getAttribute("error") != null) { %>
    <div style="background:#f8d7da;color:#721c24;padding:10px;border-radius:8px;margin-bottom:15px;">
      ⚠️ <%= request.getAttribute("error") %>
    </div>
  <% } %>

  <form action="<%=request.getContextPath()%>/NuevoEmpleadoServlet" method="post" class="form-group">

    <div class="form-control">
      <label>Nombre:</label>
      <input type="text" name="nombre" required>
    </div>

    <div class="form-control">
      <label>Apellidos:</label>
      <input type="text" name="apellidos" required>
    </div>

    <div class="form-control">
      <label>Identificación:</label>
      <input type="text" name="identificacion" required>
    </div>

    <div class="form-control">
      <label>Contacto:</label>
      <input type="text" name="telefono" required>
    </div>

    <div class="form-control">
      <label>Contacto de Emergencia:</label>
      <input type="text" name="contacto_emergencia" required>
    </div>

    <div class="form-control">
      <label>Correo Electrónico:</label>
      <input type="email" name="correo" required>
    </div>

    <div class="form-control">
      <label>Género:</label>
      <select name="genero" required>
        <option value="Masculino">Masculino</option>
        <option value="Femenino">Femenino</option>
        <option value="Otro">Otro</option>
      </select>
    </div>

    <div class="form-control">
      <label>Ciudad:</label>
      <input type="text" name="ciudad" required>
    </div>

    <div class="form-control">
      <label>Dirección:</label>
      <input type="text" name="direccion" required>
    </div>

    <div class="form-control">
      <label>Cargo:</label>
      <select name="id_cargo" required>
        <%
          List<Cargo> cargos = (List<Cargo>) request.getAttribute("listaCargos");
          if (cargos != null) {
            for (Cargo c : cargos) {
        %>
              <option value="<%=c.getIdCargo()%>"><%=c.getNombreCargo()%></option>
        <%
            }
          }
        %>
      </select>
    </div>

    <div class="form-control">
      <label>
        <input type="checkbox" name="generarContrasena" id="generarPass" onchange="generarContrasena()">
        Generar Contraseña
      </label>
      <input type="text" id="passwordVisible" placeholder="Aquí aparecerá la contraseña" readonly>
      <input type="hidden" name="password" id="password">
    </div>

    <script>
      document.addEventListener("DOMContentLoaded", function () {
        const cb = document.getElementById("generarPass");
        if (cb) {
          cb.addEventListener("change", generarContrasena);
          if (cb.checked) generarContrasena();
        }
      });
    </script>

    <button type="submit">Guardar</button>
  </form>
</main>

<script>
  function toggleSubmenu() {
    const submenu = document.getElementById("submenuPersonal");
    submenu.style.display = submenu.style.display === "block" ? "none" : "block";
  }

  function generarContrasena() {
    const checked = document.getElementById("generarPass").checked;
    const passwordInput = document.getElementById("password");
    const passwordVisible = document.getElementById("passwordVisible");
    if (checked) {
      const caracteres = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
      let pass = "";
      for (let i = 0; i < 10; i++) {
        pass += caracteres.charAt(Math.floor(Math.random() * caracteres.length));
      }
      passwordInput.value = pass;
      passwordVisible.value = pass;
    } else {
      passwordInput.value = "";
      passwordVisible.value = "";
    }
  }
</script>

</body>
</html>
