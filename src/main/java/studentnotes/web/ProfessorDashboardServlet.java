package studentnotes.web;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import studentnotes.model.Note;
import studentnotes.model.User;
import studentnotes.proxy.AccessDeniedException;
import studentnotes.proxy.NotesService;
import studentnotes.proxy.ProxyNotes;
import studentnotes.proxy.RealNotes;

/**
 * Espace Professeur : console de consultation et de modification de toutes les notes via ProxyNotes.
 */
@WebServlet("/prof")
public class ProfessorDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("currentUser") instanceof User currentUser)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        consumeFlash(session, request);

        NotesService proxy = new ProxyNotes(new RealNotes(), currentUser);
        String studentIdParam = request.getParameter("studentId");
        Integer filterStudentId = parsePositiveInt(studentIdParam);

        try {
            List<User> students = proxy.getAllStudents();
            List<Note> notes = (filterStudentId != null)
                    ? proxy.getNotesForStudent(filterStudentId)
                    : proxy.getAllNotes();

            Map<Integer, Double> studentAverages = computeStudentAverages(notes);
            double classAverage = computeAverage(notes);

            request.setAttribute("students", students);
            request.setAttribute("notes", notes);
            request.setAttribute("filterStudentId", filterStudentId);
            request.setAttribute("studentAverages", studentAverages);
            request.setAttribute("classAverage", classAverage);
            request.getRequestDispatcher("/prof.jsp").forward(request, response);
        } catch (AccessDeniedException ex) {
            session.setAttribute("flashError", ex.getMessage());
            response.sendRedirect(request.getContextPath() + "/etudiant");
        } catch (SQLException ex) {
            request.setAttribute("errorMessage",
                    "Erreur lors du chargement des notes depuis MySQL.");
            request.getRequestDispatcher("/prof.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("currentUser") instanceof User currentUser)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String noteIdParam = request.getParameter("noteId");
        String valeurParam = request.getParameter("valeur");
        String filterStudentIdParam = request.getParameter("filterStudentId");
        Integer filterStudentId = parsePositiveInt(filterStudentIdParam);

        String redirectUrl = request.getContextPath() + "/prof"
                + (filterStudentId != null ? "?studentId=" + filterStudentId : "");

        int noteId;
        double newValeur;
        try {
            noteId = Integer.parseInt(noteIdParam == null ? "" : noteIdParam.trim());
            String normalized = valeurParam == null ? "" : valeurParam.trim().replace(',', '.');
            newValeur = Double.parseDouble(normalized);
        } catch (NumberFormatException ex) {
            session.setAttribute("flashError", "Veuillez saisir une note numérique valide (entre 0 et 20).");
            response.sendRedirect(redirectUrl);
            return;
        }

        NotesService proxy = new ProxyNotes(new RealNotes(), currentUser);
        try {
            boolean updated = proxy.updateNote(noteId, newValeur);
            if (updated) {
                session.setAttribute("flashSuccess", "Note mise à jour avec succès.");
            } else {
                session.setAttribute("flashError", "Note introuvable dans la base de données.");
            }
            response.sendRedirect(redirectUrl);
        } catch (AccessDeniedException ex) {
            session.setAttribute("flashError", ex.getMessage());
            response.sendRedirect(request.getContextPath() + "/etudiant");
        } catch (IllegalArgumentException ex) {
            session.setAttribute("flashError", ex.getMessage());
            response.sendRedirect(redirectUrl);
        } catch (SQLException ex) {
            session.setAttribute("flashError", "Erreur lors de l'enregistrement de la note.");
            response.sendRedirect(redirectUrl);
        }
    }

    private void consumeFlash(HttpSession session, HttpServletRequest request) {
        Object success = session.getAttribute("flashSuccess");
        if (success != null) {
            request.setAttribute("successMessage", success.toString());
            session.removeAttribute("flashSuccess");
        }
        Object error = session.getAttribute("flashError");
        if (error != null) {
            request.setAttribute("errorMessage", error.toString());
            session.removeAttribute("flashError");
        }
    }

    private Integer parsePositiveInt(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            int parsed = Integer.parseInt(value.trim());
            return parsed > 0 ? parsed : null;
        } catch (NumberFormatException ex) {
            return null;
        }
    }

    private double computeAverage(List<Note> notes) {
        if (notes == null || notes.isEmpty()) {
            return 0.0;
        }
        double sum = 0.0;
        for (Note n : notes) {
            sum += n.getValeur();
        }
        return sum / notes.size();
    }

    private Map<Integer, Double> computeStudentAverages(List<Note> notes) {
        Map<Integer, List<Double>> grouped = new LinkedHashMap<>();
        for (Note n : notes) {
            grouped.computeIfAbsent(n.getStudentId(), k -> new ArrayList<>()).add(n.getValeur());
        }
        Map<Integer, Double> averages = new LinkedHashMap<>();
        for (Map.Entry<Integer, List<Double>> entry : grouped.entrySet()) {
            double sum = 0.0;
            for (double val : entry.getValue()) {
                sum += val;
            }
            averages.put(entry.getKey(), sum / entry.getValue().size());
        }
        return averages;
    }
}
