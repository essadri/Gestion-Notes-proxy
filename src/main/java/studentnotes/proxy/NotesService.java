package studentnotes.proxy;

import java.sql.SQLException;
import java.util.List;
import studentnotes.model.Note;
import studentnotes.model.User;

/**
 * Interface commune implémentée par RealNotes et ProxyNotes.
 */
public interface NotesService {

    List<Note> getNotesForStudent(int studentId) throws SQLException;

    List<Note> getAllNotes() throws SQLException;

    List<User> getAllStudents() throws SQLException;

    boolean updateNote(int noteId, double newValeur) throws SQLException;
}
