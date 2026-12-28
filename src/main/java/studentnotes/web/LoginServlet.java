package studentnotes.web;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import studentnotes.dao.AuthDAO;
import studentnotes.model.User;

/**
 * Gère la connexion des étudiants et des professeurs.
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private final AuthDAO authDAO = new AuthDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("currentUser") instanceof User user) {
            redirectByRole(user, request, response);
            return;
        }
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String roleParam = request.getParameter("role");

        request.setAttribute("enteredUsername", username == null ? "" : username.trim());
        request.setAttribute("selectedRole", roleParam == null ? "STUDENT" : roleParam);

        User.Role role;
        try {
            role = User.Role.valueOf(roleParam);
        } catch (Exception ex) {
            request.setAttribute("errorMessage", "Veuillez sélectionner un rôle valide.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        try {
            User authenticated = authDAO.authenticate(username, password, role);
            if (authenticated == null) {
                request.setAttribute("errorMessage",
                        "Nom d'utilisateur, mot de passe ou rôle incorrect.");
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }

            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession newSession = request.getSession(true);
            newSession.setAttribute("currentUser", authenticated);

            redirectByRole(authenticated, request, response);
        } catch (SQLException ex) {
            request.setAttribute("errorMessage",
                    "Erreur de connexion à la base de données. Veuillez réessayer.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }

    private void redirectByRole(User user, HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String target = user.isProfessor() ? "/prof" : "/etudiant";
        response.sendRedirect(request.getContextPath() + target);
    }
}
