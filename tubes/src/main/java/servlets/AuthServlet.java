package servlets;

import classes.JDBC;
import java.io.IOException;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "AuthServlet", urlPatterns = {"/AuthServlet"})
public class AuthServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        HttpSession session = request.getSession();

        if ("logout".equals(action)) {
            session.invalidate();
            response.sendRedirect("login.jsp?msg=logout");
            return;
        }

        JDBC db = new JDBC();
        if (!db.isConnected) {
            response.sendRedirect("login.jsp?err=db");
            return;
        }

        try {
            if ("login".equals(action)) {
                String email = esc(request.getParameter("email"));
                String password = esc(request.getParameter("password"));

                ResultSet rs = db.getData(
                    "SELECT * FROM users WHERE email='" + email + "' AND password='" + password + "'"
                );

                if (rs != null && rs.next()) {
                    String role = rs.getString("role");
                    session.setAttribute("user_id", rs.getInt("id"));
                    session.setAttribute("user_nama", rs.getString("nama"));
                    session.setAttribute("user_email", rs.getString("email"));
                    session.setAttribute("user_role", role);

                    if ("admin".equals(role) || "organizer".equals(role)) {
                        response.sendRedirect("admin_events.jsp");
                    } else {
                        response.sendRedirect("index.jsp");
                    }
                } else {
                    response.sendRedirect("login.jsp?err=invalid");
                }

            } else if ("register".equals(action)) {
                String nama = esc(request.getParameter("nama"));
                String email = esc(request.getParameter("email"));
                String password = esc(request.getParameter("password"));
                String role = request.getParameter("role");

                // Batasi role pendaftaran hanya 'user' atau 'organizer'
                if (!"organizer".equals(role)) {
                    role = "user";
                }

                ResultSet cek = db.getData("SELECT id FROM users WHERE email='" + email + "'");
                if (cek != null && cek.next()) {
                    response.sendRedirect("register.jsp?err=exists");
                } else {
                    db.runQuery(
                        "INSERT INTO users (nama, email, password, role) VALUES ('"
                        + nama + "', '" + email + "', '" + password + "', '" + role + "')"
                    );
                    response.sendRedirect("login.jsp?msg=registered");
                }
            }
        } catch (Exception e) {
            response.sendRedirect("login.jsp?err=error");
        } finally {
            db.disconnect();
        }
    }

    private String esc(String val) {
        if (val == null) return "";
        return val.replace("'", "''").trim();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}