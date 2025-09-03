<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // ====== CONFIG DB ======
    String dbUrl = "jdbc:mysql://localhost:3306/proyecto?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    String dbUser = "root";
    String dbPass = "admin";

    String CONTEXT_PATH = request.getContextPath();

    // ====== AUTH (validar sesión) ======
    Object usuarioObj = session.getAttribute("usuario");
    if (usuarioObj == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String username = usuarioObj.toString();

    Integer idEmpleado = null;
    Integer idCargo = null;
    String nombreCargo = null;

    List<Map<String,String>> documentos = new ArrayList<>();
    Set<String> seenIds = new HashSet<>();

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);

        // Buscar en usuarios
        try {
            ps = conn.prepareStatement("SELECT id_empleado FROM usuarios WHERE usuario = ?");
            ps.setString(1, username);
            rs = ps.executeQuery();
            if (rs.next()) {
                int tmp = rs.getInt("id_empleado");
                if (!rs.wasNull()) idEmpleado = tmp;
            }
        } finally { if (rs != null) { try { rs.close(); } catch(Exception ignore) {} } if (ps != null) { try { ps.close(); } catch(Exception ignore) {} } }

        // Si no, en empleados
        if (idEmpleado == null) {
            try {
                ps = conn.prepareStatement(
                    "SELECT id_empleado, id_cargo FROM empleados WHERE identificacion = ? OR correo = ?"
                );
                ps.setString(1, username);
                ps.setString(2, username);
                rs = ps.executeQuery();
                if (rs.next()) {
                    idEmpleado = rs.getInt("id_empleado");
                    int tmpCargo = rs.getInt("id_cargo");
                    if (!rs.wasNull()) idCargo = tmpCargo;
                }
            } finally { if (rs != null) { try { rs.close(); } catch(Exception ignore) {} } if (ps != null) { try { ps.close(); } catch(Exception ignore) {} } }
        }

        // Cargo
        if (idEmpleado != null && idCargo == null) {
            try {
                ps = conn.prepareStatement(
                    "SELECT e.id_cargo, c.nombre_cargo " +
                    "FROM empleados e LEFT JOIN cargo c ON c.id_cargo = e.id_cargo " +
                    "WHERE e.id_empleado = ?"
                );
                ps.setInt(1, idEmpleado);
                rs = ps.executeQuery();
                if (rs.next()) {
                    int tmpCargo = rs.getInt("id_cargo");
                    if (!rs.wasNull()) idCargo = tmpCargo;
                    nombreCargo = rs.getString("nombre_cargo");
                }
            } finally { if (rs != null) { try { rs.close(); } catch(Exception ignore) {} } if (ps != null) { try { ps.close(); } catch(Exception ignore) {} } }
        }

        boolean isAdmin = false;
        if (nombreCargo != null && nombreCargo.equalsIgnoreCase("administrador")) isAdmin = true;
        if (!isAdmin && idCargo != null && idCargo == 1) isAdmin = true;

        if (isAdmin) {
            ps = conn.prepareStatement(
                "SELECT id_documento, nombre_documento, fecha_subida, ruta FROM documentos ORDER BY fecha_subida DESC"
            );
            rs = ps.executeQuery();
            while (rs.next()) {
                String id = rs.getString("id_documento");
                if (id == null || seenIds.contains(id)) continue;
                seenIds.add(id);

                Map<String,String> m = new HashMap<>();
                m.put("id", id);
                m.put("nombre", rs.getString("nombre_documento"));
                Timestamp fechaTS = rs.getTimestamp("fecha_subida");
                m.put("fecha", fechaTS != null ? fechaTS.toString() : "");
                String ruta = rs.getString("ruta");
                if (ruta == null) ruta = "";
                m.put("ruta", ruta);
                m.put("rutaEsc", ruta.replace("\\", "\\\\").replace("'", "\\'"));
                documentos.add(m);
            }
            try { rs.close(); } catch(Exception ignore) {}
            try { ps.close(); } catch(Exception ignore) {}
        } else if (idEmpleado != null) {
            // propios
            ps = conn.prepareStatement(
                "SELECT id_documento, nombre_documento, fecha_subida, ruta " +
                "FROM documentos WHERE id_empleado = ? ORDER BY fecha_subida DESC"
            );
            ps.setInt(1, idEmpleado);
            rs = ps.executeQuery();
            while (rs.next()) {
                String id = rs.getString("id_documento");
                if (id == null || seenIds.contains(id)) continue;
                seenIds.add(id);

                Map<String,String> m = new HashMap<>();
                m.put("id", id);
                m.put("nombre", rs.getString("nombre_documento"));
                Timestamp fechaTS = rs.getTimestamp("fecha_subida");
                m.put("fecha", fechaTS != null ? fechaTS.toString() : "");
                String ruta = rs.getString("ruta");
                if (ruta == null) ruta = "";
                m.put("ruta", ruta);
                m.put("rutaEsc", ruta.replace("\\", "\\\\").replace("'", "\\'"));
                documentos.add(m);
            }
            try { rs.close(); } catch(Exception ignore) {}
            try { ps.close(); } catch(Exception ignore) {}

            // asignados
            ps = conn.prepareStatement(
                "SELECT d.id_documento, d.nombre_documento, d.fecha_subida, d.ruta " +
                "FROM documentos d " +
                "INNER JOIN documentos_asignados da ON d.id_documento = da.id_documento " +
                "WHERE da.id_empleado = ? ORDER BY d.fecha_subida DESC"
            );
            ps.setInt(1, idEmpleado);
            rs = ps.executeQuery();
            while (rs.next()) {
                String id = rs.getString("id_documento");
                if (id == null || seenIds.contains(id)) continue;
                seenIds.add(id);

                Map<String,String> m = new HashMap<>();
                m.put("id", id);
                m.put("nombre", rs.getString("nombre_documento"));
                Timestamp fechaTS = rs.getTimestamp("fecha_subida");
                m.put("fecha", fechaTS != null ? fechaTS.toString() : "");
                String ruta = rs.getString("ruta");
                if (ruta == null) ruta = "";
                m.put("ruta", ruta);
                m.put("rutaEsc", ruta.replace("\\", "\\\\").replace("'", "\\'"));
                documentos.add(m);
            }
            try { rs.close(); } catch(Exception ignore) {}
            try { ps.close(); } catch(Exception ignore) {}
        }

    } catch (Exception ex) {
        out.println("<div style='color:red;padding:10px;'>Error al cargar documentos: " + ex.getMessage() + "</div>");
    } finally {
        try { if (rs != null) rs.close(); } catch(Exception ignore) {}
        try { if (ps != null) ps.close(); } catch(Exception ignore) {}
        try { if (conn != null) conn.close(); } catch(Exception ignore) {}
    }
%>

<%
 
  String context = request.getContextPath();
  String uri = request.getRequestURI();
  String current = uri.substring(context.length());
  String active = (String) request.getAttribute("active");
  if (active == null) {
      if (current.contains("subirDocumentos")) active = "subirDocumentos";
      else if (current.contains("documentosRecibidos")) active = "documentosRecibidos";
      else active = "documentos";
  }
%>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Mis Documentos</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap" rel="stylesheet">
  <script src="https://unpkg.com/lucide@latest"></script>
  <style>
    * { margin:0; padding:0; box-sizing:border-box; font-family: 'Inter', sans-serif; }

    body {
      display: flex;
      min-height: 100vh;
      background-image: url('<%= request.getContextPath() %>/imagenes/Fondo_rosa_salmon.jpg');
      background-size: cover;
      background-position: center;
      background-repeat: no-repeat;
      background-attachment: fixed;
      color: #000;
    }

    /* Sidebar colapsable */
    .sidebar {
      height: 100vh;
      width: 250px;
      background: #f8f5f2;
      border-right: 1px solid #ddd;
      padding: 20px 15px;
      position: fixed;
      left: 0;
      top: 0;
      transition: width 0.28s ease;
      overflow-x: hidden;
      z-index: 50;
    }
    .sidebar.collapsed { width: 60px; }
    .sidebar img {
      width: 120px;
      display:block;
      margin: 0 auto 22px;
      transition: width .28s ease, margin .28s ease;
    }
    .sidebar.collapsed img { width: 40px; margin-bottom: 12px; }
    .sidebar nav { margin-top: 6px; }
    .sidebar nav a {
      display:flex;
      align-items:center;
      padding:12px;
      color:#333;
      text-decoration:none;
      border-left:3px solid transparent;
      margin-bottom:8px;
      font-size:15px;
    }
    .sidebar nav a:hover, .sidebar nav a.active {
      background-color:#ffe5e0;
      border-left:3px solid #fca5a5;
    }
    .sidebar .text { margin-left:10px; white-space:nowrap; transition:opacity .25s ease; }
    .sidebar.collapsed .text { opacity:0; pointer-events:none; }

    .toggle-btn {
      position: absolute;
      top: 12px;
      right: -15px;
      background: #f8f5f2;
      border-radius: 50%;
      width: 30px;
      height: 30px;
      text-align: center;
      line-height: 30px;
      cursor: pointer;
      border: 1px solid #ccc;
      font-size: 14px;
      z-index:60;
    }

    /* Submenú */
    .submenu { margin-bottom: 6px; }
    .submenu .submenu-btn { display:flex; justify-content:space-between; align-items:center; cursor:pointer; width:100%; background:none; border:none; padding:0; font-size:15px; color: #333; text-align:left; padding:12px; }
    .submenu .submenu-content { display:none; flex-direction:column; margin-left: 12px; margin-top:6px; }
    .submenu.open .submenu-content { display:flex; }
    .submenu .submenu-content a { padding:8px 10px; border-radius:6px; text-decoration:none; color:#333; background:#fdfdfd; margin-bottom:6px; font-size:14px; }
    .submenu .submenu-content a:hover, .submenu .submenu-content a.active { background:#ffe5e0; }
    .submenu .arrow { transition: transform .28s ease; }
    .submenu.open .arrow { transform: rotate(180deg); }

    /* MAIN (contenido) */
    .main {
      flex:1;
      padding: 30px;
      margin-left: 250px;
      transition: margin-left .28s ease;
    }
    .sidebar.collapsed ~ .main { margin-left: 60px; }

    .topbar { display:flex; justify-content:flex-end; align-items:center; margin-bottom:16px; font-weight:bold; }

    h2 { font-size:1.8em; margin-bottom:6px; font-family: Georgia, serif; }
    p.lead { margin-bottom:18px; color:#333; }

    .document-container {
      background: rgba(255,255,255,0.98);
      border-radius: 12px;
      padding: 24px;
      box-shadow: 0 8px 20px rgba(0,0,0,0.08);
      backdrop-filter: blur(2px);
    }
    .search-bar { margin-bottom:16px; }
    .search-bar input { width:100%; padding:10px 15px; border-radius:24px; border:1px solid #ddd; font-size:14px; }

    table { width:100%; border-collapse:collapse; background:transparent; }
    thead tr th { text-align:left; padding:12px 10px; font-weight:600; color:#333; border-bottom:1px solid #eef0f2; }
    tbody tr td { padding:12px 10px; border-bottom:1px solid #f1f1f1; font-size:15px; vertical-align:middle; }
    .download-icon { cursor:pointer; font-size:18px; padding:6px; border-radius:6px; }
    .download-icon:hover { background:#fff0ef; color:#c65; }

    #toast-container { position: fixed; top:20px; right:20px; z-index:9999; display:flex; flex-direction:column; gap:10px; }
    .toast { padding:12px 18px; border-radius:8px; color:#fff; min-width:180px; font-size:14px; opacity:0; transform:translateY(-10px); transition:all .25s ease; }
    .toast.success { background:#28a745; } .toast.error { background:#dc3545; } .toast.show { opacity:1; transform:translateY(0); }

    @media (max-width: 768px) {
      .sidebar { display:none; }
      .main { margin-left: 0; padding: 20px; }
    }
  </style>
</head>
<body>

  <!-- Sidebar -->
  <div class="sidebar" id="sidebar">
    <div class="toggle-btn" onclick="toggleSidebar()">◀</div>
    <img src="<%= request.getContextPath() %>/imagenes/milogo.jpg" alt="Logo" />
    <nav>
      <a href="<%= request.getContextPath() %>/perfil.jsp" class="<%= "perfil".equals(active) ? "active" : "" %>">👤 <span class="text">Perfil</span></a>
      <a href="<%= request.getContextPath() %>/dashboard.jsp" class="<%= "dashboard".equals(active) ? "active" : "" %>">🪟 <span class="text">Paneles</span></a>

      <!-- Submenú Documentos -->
      <div class="submenu <%= ("documentos".equals(active) || "subirDocumentos".equals(active) || "documentosRecibidos".equals(active)) ? "open" : "" %>" id="submenu-docs">
        <button class="submenu-btn" type="button">
          <span>📄 <span class="text">Documentos</span></span>
          <span class="arrow">▼</span>
        </button>
        <div class="submenu-content">
          <a href="<%= request.getContextPath() %>/documentos.jsp" class="<%= "documentos".equals(active) ? "active" : "" %>"><span class="text">Mis documentos</span></a>
          <a href="<%= request.getContextPath() %>/subirDocumentos.jsp" class="<%= "subirDocumentos".equals(active) ? "active" : "" %>"><span class="text">Subir archivo</span></a>
          <a href="<%= request.getContextPath() %>/documentosRecibidos.jsp" class="<%= "documentosRecibidos".equals(active) ? "active" : "" %>"><span class="text">Documentos recibidos</span></a>
        </div>
      </div>

      <!-- Submenú Personal -->
      <div class="submenu <%= ("personal".equals(active) || "nuevoPersonal".equals(active)) ? "open" : "" %>">
        <button class="submenu-btn" type="button">
          <span>🧑 <span class="text">Personal</span></span>
          <span class="arrow">▼</span>
        </button>
        <div class="submenu-content">
          <a href="<%= request.getContextPath() %>/personal.jsp" class="<%= "personal".equals(active) ? "active" : "" %>"><span class="text">Lista de empleados</span></a>
          <a href="<%= request.getContextPath() %>/nuevoPersonal.jsp" class="<%= "nuevoPersonal".equals(active) ? "active" : "" %>"><span class="text">Nuevo empleado</span></a>
        </div>
      </div>

      <a href="<%= request.getContextPath() %>/ayuda.jsp" class="<%= "ayuda".equals(active) ? "active" : "" %>">❓ <span class="text">Ayuda</span></a>
      <a href="<%= request.getContextPath() %>/LogoutServlet" onclick="cerrarSesion(event)">🔓 <span class="text">Cerrar Sesión</span></a>
    </nav>
  </div>

  <!-- Main -->
  <div class="main">
    <div class="topbar">
      <span>👤 <%= username %></span>
    </div>

    <h2>Documentos</h2>
    <p class="lead">Bienvenid@ de nuevo.</p>

    <div class="document-container">
      <h3>Mis documentos</h3>

      <div class="search-bar">
        <input type="text" id="buscador" placeholder="🔍 Buscar por nombre" onkeyup="filtrarTabla()">
      </div>

      <table>
        <thead>
          <tr>
            <th>Nombre</th>
            <th>Fecha</th>
            <th>Descargar</th>
          </tr>
        </thead>
        <tbody id="tablaDocumentos">
          <%
            if (documentos.isEmpty()) {
          %>
            <tr><td colspan="3">No tienes documentos disponibles</td></tr>
          <%
            } else {
              for (Map<String,String> d : documentos) {
          %>
            <tr>
              <td><span class="icon-pdf">📄</span><%= d.get("nombre") %></td>
              <td><%= d.get("fecha") != null && !d.get("fecha").isEmpty() ? d.get("fecha") : "—" %></td>
              <td>
                <span class="download-icon" title="Descargar" onclick="descargarArchivo('<%= d.get("rutaEsc") %>')">⬇️</span>
              </td>
            </tr>
          <%
              }
            }
          %>
        </tbody>
      </table>
    </div>
  </div>

  <div id="toast-container"></div>

  <script>
    lucide.createIcons();

    const CONTEXT_PATH = '<%= request.getContextPath() %>';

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

    function mostrarToast(mensaje, tipo = 'success') {
      const container = document.getElementById('toast-container');
      const toast = document.createElement('div');
      toast.className = `toast ${tipo}`;
      toast.innerText = mensaje;
      container.appendChild(toast);
      setTimeout(() => { toast.classList.add('show'); }, 50);
      setTimeout(() => {
        toast.classList.remove('show');
        setTimeout(()=> toast.remove(), 250);
      }, 3000);
    }

    function descargarArchivo(ruta) {
      if (!ruta) { mostrarToast("Ruta no válida.", "error"); return; }
      let fullPath = ruta;
      if (!/^https?:\/\//i.test(ruta)) {
        if (ruta.startsWith('/')) fullPath = CONTEXT_PATH + ruta;
        else fullPath = CONTEXT_PATH + '/' + ruta;
      }
      fetch(fullPath)
        .then(response => { if (!response.ok) throw new Error("Archivo no encontrado"); return response.blob(); })
        .then(blob => {
          const url = window.URL.createObjectURL(blob);
          const a = document.createElement('a');
          a.href = url;
          const parts = fullPath.split(/[\/\\\\]/);
          a.download = parts[parts.length - 1] || 'archivo';
          document.body.appendChild(a); a.click(); a.remove();
          window.URL.revokeObjectURL(url);
          mostrarToast("Descarga exitosa.", "success");
        })
        .catch(err => { mostrarToast("Error: " + err.message, "error"); });
    }

    function filtrarTabla() {
      const input = document.getElementById('buscador');
      const filtro = input.value.toLowerCase();
      const filas = document.getElementById('tablaDocumentos').getElementsByTagName('tr');
      for (let i = 0; i < filas.length; i++) {
        const td = filas[i].getElementsByTagName('td')[0];
        if (td) {
          const txt = (td.textContent || td.innerText).toLowerCase();
          filas[i].style.display = txt.indexOf(filtro) > -1 ? '' : 'none';
        }
      }
    }

    function cerrarSesion(event) {
      event.preventDefault();
      if (confirm("¿Estás seguro de que quieres cerrar sesión?")) {
        window.location.href = CONTEXT_PATH + '/LogoutServlet';
      }
    }
  </script>

</body>
</html>
