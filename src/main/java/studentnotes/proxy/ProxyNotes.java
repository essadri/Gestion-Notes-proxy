package studentnotes.proxy;

import java.sql.SQLException;
import java.util.List;
import java.util.Objects;
import studentnotes.model.Note;
import studentnotes.model.User;

/**
 * Protection Proxy contrôlant l'accès aux notes selon le rôle et l'identité de l'utilisateur.
 */
public class ProxyNotes implements NotesService {

    private final RealNotes realNotes;
    private final User currentUser;

    public ProxyNotes(RealNotes realNotes, User currentUser) {
        this.realNotes = Objects.requireNonNull(realNotes, "RealNotes ne peut pas être null");
        this.currentUser = Objects.requireNonNull(currentUser, "L'utilisateur courant est requis");
    }

    @Override
    public List<Note> getNotesForStudent(int studentId) throws SQLException {
        boolean allowed = currentUser.isProfessor()
                || (currentUser.isStudent() && currentUser.getId() == studentId);

        if (!allowed) {
            throw new AccessDeniedException(
                    "Accès refusé : vous ne pouvez consulter que vos propres notes.");
        }
        return realNotes.getNotesForStudent(studentId);
    }

    @Override
    public List<Note> getAllNotes() throws SQLException {
        if (!currentUser.isProfessor()) {
            throw new AccessDeniedException(
                    "Accès refusé : cet espace est réservé aux professeurs.");
        }
        return realNotes.getAllNotes();
    }

    @Override
    public List<User> getAllStudents() throws SQLException {
        if (!currentUser.isProfessor()) {
            throw new AccessDeniedException(
                    "Accès refusé : cet espace est réservé aux professeurs.");
        }
        return realNotes.getAllStudents();
    }

    @Override
    public boolean updateNote(int noteId, double newValeur) throws SQLException {
        if (!currentUser.isProfessor()) {
            throw new AccessDeniedException(
                    "Accès refusé : seul un professeur peut modifier une note.");
        }
        if (Double.isNaN(newValeur) || newValeur < 0.0 || newValeur > 20.0) {
            throw new IllegalArgumentException("La note doit être comprise entre 0 et 20.");
        }
        return realNotes.updateNote(noteId, newValeur);
    }
}
