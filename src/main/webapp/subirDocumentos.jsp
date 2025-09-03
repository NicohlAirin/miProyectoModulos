<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page session="true" %>
<%
    // validar sesión
    if (session == null || session.getAttribute("usuario") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String username = session.getAttribute("usuario").toString();

    
    String context = request.getContextPath();
    String uri = request.getRequestURI();
    String current = uri.substring(context.length());
    String active = (String) request.getAttribute("active");
    if (active == null) {
        if (current.contains("documentosRecibidos")) active = "documentosRecibidos";
        else active = "subirDocumentos";
    }
%>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Subir Documento</title>

  
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap" rel="stylesheet">

  <style>
    /* Reseteo y tipografía */
    * { box-sizing: border-box; margin:0; padding:0; font-family: 'Inter', sans-serif; }
    body {
      display:flex;
      min-height:100vh;
      background-image: url('<%= request.getContextPath() %>/imagenes/Fondo_rosa_salmon.jpg');
      background-size:cover; background-position:center; background-repeat:no-repeat; background-attachment:fixed;
      color: #000;
    }

    
    .sidebar {
      height:100vh;
      width:250px;
      background:#f8f5f2;
      border-right:1px solid #ddd;
      padding:20px 15px;
      position:fixed;
      left:0; top:0;
      transition: width .28s ease;
      overflow-x:hidden;
      z-index:50;
    }
    .sidebar.collapsed { width:60px; }
    .sidebar img { width:120px; display:block; margin:0 auto 22px; transition: width .28s ease, margin .28s ease; }
    .sidebar.collapsed img { width:40px; margin-bottom:12px; }

    .sidebar nav { margin-top:6px; }
    .sidebar nav a {
      display:flex; align-items:center;
      padding:12px; color:#333; text-decoration:none;
      border-left:3px solid transparent; margin-bottom:8px;
      font-size:15px;
    }
    .sidebar nav a:hover, .sidebar nav a.active {
      background-color:#ffe5e0; border-left:3px solid #fca5a5;
    }
    .sidebar .text { margin-left:10px; white-space:nowrap; transition: opacity .25s ease; }
    .sidebar.collapsed .text { opacity:0; pointer-events:none; }

    .toggle-btn {
      position:absolute; top:12px; right:-15px;
      background:#f8f5f2; border-radius:50%; width:30px; height:30px;
      text-align:center; line-height:30px; cursor:pointer; border:1px solid #ccc; font-size:14px; z-index:60;
    }

   
    .submenu { margin-bottom:6px; }
    .submenu .submenu-btn {
      display:flex; justify-content:space-between; align-items:center;
      cursor:pointer; width:100%; background:none; border:none;
      font-size:15px; color:#333; text-align:left; padding:12px;
    }
    .submenu .submenu-content {
      display:none; flex-direction:column; margin-left:12px; margin-top:6px;
    }
    .submenu.open .submenu-content { display:flex; }
    .submenu .submenu-content a {
      padding:8px 10px; border-radius:6px; text-decoration:none; color:#333;
      background:#fdfdfd; margin-bottom:6px; font-size:14px;
    }
    .submenu .submenu-content a:hover, .submenu .submenu-content a.active { background:#ffe5e0; }
    .submenu .arrow { transition: transform .28s ease; }
    .submenu.open .arrow { transform: rotate(180deg); }

    /* MAIN */
    .main { flex:1; padding:30px; margin-left:250px; transition: margin-left .28s ease; }
    .sidebar.collapsed ~ .main { margin-left:60px; }

    .topbar { display:flex; justify-content:flex-end; align-items:center; margin-bottom:16px; font-weight:bold; }
    h1 { margin:0; font-size:1.8em; font-family: Georgia, serif; }
    p.lead { margin-bottom:18px; color:#333; }

    .tabs { display:flex; border-bottom:1.5px solid #f0cfc7; margin-bottom:20px; }
    .tab { margin-right:30px; padding-bottom:10px; font-weight:bold; color:#000; cursor:pointer; text-decoration:none; }
    .tab.active { border-bottom:2px solid #000; }

    
    .upload-section { margin-top:20px; }
    .info { display:flex; justify-content:space-between; font-size:14px; color:#777; margin-bottom:10px; }

    .upload-box {
      border:2px dashed #ccc;
      padding:30px;
      text-align:center;
      border-radius:10px;
      margin-bottom:20px;
      position:relative;
      background: #fff;
      box-shadow: 0 4px 12px rgba(0,0,0,0.04);
    }
    .upload-box input[type="file"] { display:none; }
    .upload-box label {
      display:inline-block;
      font-size:18px;
      cursor:pointer;
      color:#f2977f;
      user-select:none;
    }
    .upload-icon {
      font-size:40px;
      margin-bottom:10px;
      color:#aaa;
      display:block;
    }
    #fileList {
      margin-top:12px;
      color:#555;
      font-size:14px;
      word-break:break-word;
    }

    textarea {
      width:100%;
      padding:10px;
      font-size:16px;
      border:1px solid #ccc;
      border-radius:5px;
      resize:vertical;
      margin-bottom:20px;
      background:#fff;
    }

    .buttons { display:flex; gap:20px; }
    button {
      padding:10px 30px; border:none; border-radius:20px; font-size:16px; cursor:pointer;
    }
    .submit { background-color:#f2977f; color:#fff; }
    .cancel { border:1px solid #ccc; background:#fff; }

    .status { margin-top:15px; font-weight:bold; }
    .success { color:green; } .error { color:red; }

  
    #toast-container { position: fixed; top:20px; right:20px; z-index:9999; display:flex; flex-direction:column; gap:10px; }
    .toast { padding:12px 18px; border-radius:8px; color:#fff; min-width:180px; font-size:14px; opacity:0; transform:translateY(-10px); transition:all .25s ease; }
    .toast.success { background:#28a745; } .toast.error { background:#dc3545; } .toast.show { opacity:1; transform:translateY(0); }

    @media (max-width:768px) {
      .sidebar { display:none; }
      .main { margin-left:0; padding:16px; }
    }
  </style>
</head>
<body>

 
  <div class="sidebar" id="sidebar">
    <div class="toggle-btn" onclick="toggleSidebar()">◀</div>
    <img src="<%= request.getContextPath() %>/imagenes/milogo.jpg" alt="Logo" />
    <nav>
      <a href="<%= request.getContextPath() %>/perfil.jsp" class="<%= "perfil".equals(active) ? "active" : "" %>">👤 <span class="text">Perfil</span></a>
      <a href="<%= request.getContextPath() %>/dashboard.jsp" class="<%= "dashboard".equals(active) ? "active" : "" %>">🪟 <span class="text">Paneles</span></a>

      <!-- Documentos -->
      <div class="submenu <%= ("documentos".equals(active) || "subirDocumentos".equals(active) || "documentosRecibidos".equals(active)) ? "open" : "" %>">
        <button class="submenu-btn" type="button">
          <span>📄 <span class="text">Documentos</span></span>
          <span class="arrow">▼</span>
        </button>
        <div class="submenu-content">
          <a href="<%= request.getContextPath() %>/documentos.jsp" class="<%= "documentos".equals(active) ? "active" : "" %>">📑 Mis documentos</a>
          <a href="<%= request.getContextPath() %>/subirDocumentos.jsp" class="<%= "subirDocumentos".equals(active) ? "active" : "" %>">⬆️ Subir Documento</a>
          <a href="<%= request.getContextPath() %>/documentosRecibidos.jsp" class="<%= "documentosRecibidos".equals(active) ? "active" : "" %>">📥 Documentos recibidos</a>
        </div>
      </div>

     
      <div class="submenu <%= ("personal".equals(active) || "nuevoPersonal".equals(active)) ? "open" : "" %>">
        <button class="submenu-btn" type="button">
          <span>🧑 <span class="text">Personal</span></span>
          <span class="arrow">▼</span>
        </button>
        <div class="submenu-content">
          <a href="<%= request.getContextPath() %>/personal.jsp" class="<%= "personal".equals(active) ? "active" : "" %>">📋 Lista de empleados</a>
          <a href="<%= request.getContextPath() %>/nuevoPersonal.jsp" class="<%= "nuevoPersonal".equals(active) ? "active" : "" %>">➕ Nuevo empleado</a>
        </div>
      </div>

      <a href="<%= request.getContextPath() %>/ayuda.jsp" class="<%= "ayuda".equals(active) ? "active" : "" %>">❓ <span class="text">Ayuda</span></a>
      <a href="<%= request.getContextPath() %>/LogoutServlet" onclick="cerrarSesion(event)">🔓 <span class="text">Cerrar Sesión</span></a>
    </nav>
  </div>

  <!-- MAIN -->
  <div class="main">
    <div class="topbar">
      <span>👤 <%= username %></span>
    </div>

    <h1>Documentos</h1>
    <p class="lead">Bienvenid@ de nuevo, sube tus documentos aquí</p>


    <div class="upload-section">
      <div class="info">
        <div>📁 Tamaño máximo: 250 MB</div>
        <div>📌 Tipos aceptados: <span style="color:#f2977f;">Todos</span></div>
      </div>

      <form action="<%= request.getContextPath() %>/SubirDocumentoServlet" method="post" enctype="multipart/form-data">
        <div class="upload-box" id="drop-area" aria-label="Área de subida de archivos">
          <div class="upload-icon" aria-hidden="true">📁</div>
          <label for="fileInput">Subir Archivos Aquí</label>
          <input type="file" id="fileInput" name="fileInput" required>
          <p id="fileList">Ningún archivo seleccionado</p>
        </div>

        <textarea name="mensaje" id="mensaje" placeholder="Nombre del archivo"></textarea>

        <div class="buttons">
          <button type="submit" class="submit">Subir</button>
          <button type="reset" class="cancel">Cancelar</button>
        </div>
      </form>

      <% if (request.getAttribute("mensajeStatus") != null) { %>
        <div class="status <%= request.getAttribute("mensajeStatus").toString().contains("Error") ? "error" : "success" %>">
          <%= request.getAttribute("mensajeStatus") %>
        </div>
      <% } %>
    </div>
  </div>

  <div id="toast-container"></div>

  <script>
    // Toggle sidebar
    function toggleSidebar() {
      const sidebar = document.getElementById('sidebar');
      sidebar.classList.toggle('collapsed');
      const btn = sidebar.querySelector('.toggle-btn');
      btn.textContent = sidebar.classList.contains('collapsed') ? '▶' : '◀';
    }

    // Submenú toggle (btn)
    document.querySelectorAll('.submenu .submenu-btn').forEach(btn => {
      btn.addEventListener('click', () => {
        const parent = btn.parentElement;
        parent.classList.toggle('open');
      });
    });

    // Mostrar nombres de archivos seleccionados
    const fileInput = document.getElementById('fileInput');
    const fileList = document.getElementById('fileList');
    if (fileInput) {
      fileInput.addEventListener('change', () => {
        const archivos = Array.from(fileInput.files).map(f => f.name);
        fileList.textContent = archivos.length ? archivos.join(', ') : 'Ningún archivo seleccionado';
      });
    }

    function cerrarSesion(event) {
      event.preventDefault();
      if (confirm("¿Estás seguro de que quieres cerrar sesión?")) {
        window.location.href = '<%= request.getContextPath() %>/LogoutServlet';
      }
    }
  </script>
</body>
</html>
