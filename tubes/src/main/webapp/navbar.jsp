<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String navUser = (String) session.getAttribute("user_nama");
    String navRole = (String) session.getAttribute("user_role");
    String currentPage = request.getRequestURI();
    boolean isHost = "admin".equals(navRole) || "organizer".equals(navRole);
%>
<nav class="navbar">
    <div class="container nav-inner">
        <a href="index.jsp" class="brand">
            Event<span>Flow</span>
        </a>

        <div class="nav-links">
            <a href="index.jsp" class="nav-link <%= currentPage.contains("index.jsp") ? "active" : "" %>">Jelajahi Event</a>

            <% if (navUser != null) { %>
                <% if (isHost) { %>
                    <a href="admin_events.jsp" class="nav-link <%= currentPage.contains("admin_events.jsp") || currentPage.contains("form_event.jsp") ? "active" : "" %>">Kelola Event</a>
                    <a href="admin_registrations.jsp" class="nav-link <%= currentPage.contains("admin_registrations.jsp") ? "active" : "" %>">Peserta</a>
                <% } else { %>
                    <a href="tiket_saya.jsp" class="nav-link <%= currentPage.contains("tiket_saya.jsp") || currentPage.contains("e_ticket.jsp") ? "active" : "" %>">Tiket Saya</a>
                <% } %>
                <span class="nav-link" style="color: #fff; font-weight: 600;">Hai, <%= navUser %></span>
                <a href="AuthServlet?action=logout" class="btn btn-danger-soft btn-sm">Logout</a>
            <% } else { %>
                <a href="login.jsp" class="btn btn-secondary btn-sm">Masuk</a>
                <a href="register.jsp" class="btn btn-primary btn-sm">Daftar</a>
            <% } %>
        </div>
    </div>
</nav>