package studentnotes.web;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Collections;
import java.util.List;
import studentnotes.model.Note;
import studentnotes.model.User;
import studentnotes.proxy.AccessDeniedException;
import studentnotes.proxy.NotesService;
import studentnotes.proxy.ProxyNotes;
import studentnotes.proxy.RealNotes;

/**
 * Espace Étudiant : affiche uniquement les notes de l'étudiant connecté via ProxyNotes.
 */
@WebServlet("/etudiant")
public class StudentDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("currentUser") instanceof User currentUser)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Object flashError = session.getAttribute("flashError");
        if (flashError != null) {
            request.setAttribute("errorMessage", flashError.toString());
            session.removeAttribute("flashError");
        }

        String studentIdParam = request.getParameter("studentId");
        if (currentUser.isProfessor() && (studentIdParam == null || studentIdParam.isBlank())) {
            response.sendRedirect(request.getContextPath() + "/prof");
            return;
        }

        int targetStudentId = currentUser.getId();
        if (studentIdParam != null && !studentIdParam.isBlank()) {
            try {
                targetStudentId = Integer.parseInt(studentIdParam.trim());
            } catch (NumberFormatException ex) {
                request.setAttribute("errorMessage", "Identifiant étudiant invalide.");
            }
        }

        NotesService proxy = new ProxyNotes(new RealNotes(), currentUser);
        List<Note> notes = Collections.emptyList();

        try {
            notes = proxy.getNotesForStudent(targetStudentId);
        } catch (AccessDeniedException ex) {
            request.setAttribute("errorMessage", ex.getMessage());
            if (currentUser.isStudent()) {
                try {
                    notes = proxy.getNotesForStudent(currentUser.getId());
                } catch (SQLException sqlEx) {
                    request.setAttribute("errorMessage",
                            "Impossible de charger vos notes depuis la base de données.");
                }
            }
        } catch (SQLException ex) {
            request.setAttribute("errorMessage",
                    "Impossible de charger vos notes depuis la base de données.");
        }

        double sum = 0.0;
        for (Note note : notes) {
            sum += note.getValeur();
        }
        double moyenne = notes.isEmpty() ? 0.0 : sum / notes.size();

        String studentDisplayName = currentUser.getFullName();
        String studentDisplayCne = currentUser.getCne();
        if (!notes.isEmpty()) {
            studentDisplayName = notes.get(0).getStudentName();
            studentDisplayCne = notes.get(0).getStudentCne();
        }

        request.setAttribute("notes", notes);
        request.setAttribute("moyenne", moyenne);
        request.setAttribute("studentDisplayName", studentDisplayName);
        request.setAttribute("studentDisplayCne", studentDisplayCne);
        request.getRequestDispatcher("/etudiant.jsp").forward(request, response);
    }
}
