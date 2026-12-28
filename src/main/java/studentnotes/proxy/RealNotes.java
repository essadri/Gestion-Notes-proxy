package studentnotes.proxy;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import studentnotes.dao.DatabaseConnection;
import studentnotes.model.Note;
import studentnotes.model.User;

/**
 * Accès direct à la base de données MySQL pour la lecture et la modification des notes.
 * Aucune vérification de droits n'est effectuée ici.
 */
public class RealNotes implements NotesService {

    private static final String NOTES_BY_STUDENT_SQL =
            "SELECT n.id, n.student_id, u.full_name, u.cne, n.matiere, n.valeur "
                    + "FROM notes n "
                    + "JOIN utilisateurs u ON n.student_id = u.id "
                    + "WHERE n.student_id = ? "
                    + "ORDER BY n.id ASC";

    private static final String ALL_NOTES_SQL =
            "SELECT n.id, n.student_id, u.full_name, u.cne, n.matiere, n.valeur "
                    + "FROM notes n "
                    + "JOIN utilisateurs u ON n.student_id = u.id "
                    + "ORDER BY u.full_name ASC, n.id ASC";

    private static final String ALL_STUDENTS_SQL =
            "SELECT id, username, full_name, role, cne "
                    + "FROM utilisateurs "
                    + "WHERE role = 'STUDENT' "
                    + "ORDER BY full_name ASC";

    private static final String UPDATE_NOTE_SQL =
            "UPDATE notes SET valeur = ? WHERE id = ?";

    @Override
    public List<Note> getNotesForStudent(int studentId) throws SQLException {
        List<Note> result = new ArrayList<>();
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(NOTES_BY_STUDENT_SQL)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    result.add(mapNote(rs));
                }
            }
        }
        return result;
    }

    @Override
    public List<Note> getAllNotes() throws SQLException {
        List<Note> result = new ArrayList<>();
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(ALL_NOTES_SQL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                result.add(mapNote(rs));
            }
        }
        return result;
    }

    @Override
    public List<User> getAllStudents() throws SQLException {
        List<User> students = new ArrayList<>();
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(ALL_STUDENTS_SQL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                students.add(new User(
                        rs.getInt("id"),
                        rs.getString("username"),
                        rs.getString("full_name"),
                        User.Role.valueOf(rs.getString("role")),
                        rs.getString("cne")));
            }
        }
        return students;
    }

    @Override
    public boolean updateNote(int noteId, double newValeur) throws SQLException {
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(UPDATE_NOTE_SQL)) {
            ps.setDouble(1, newValeur);
            ps.setInt(2, noteId);
            return ps.executeUpdate() > 0;
        }
    }

    private Note mapNote(ResultSet rs) throws SQLException {
        return new Note(
                rs.getInt("id"),
                rs.getInt("student_id"),
                rs.getString("full_name"),
                rs.getString("cne"),
                rs.getString("matiere"),
                rs.getDouble("valeur"));
    }
}
