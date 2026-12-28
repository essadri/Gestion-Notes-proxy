package studentnotes.proxy;

import java.sql.SQLException;
import java.util.List;
import studentnotes.dao.AuthDAO;
import studentnotes.model.Note;
import studentnotes.model.User;

/**
 * Programme de vérification console des règles d'authentification et du Proxy de protection sur MySQL.
 */
public class Client {

    public static void main(String[] args) throws SQLException {
        AuthDAO authDAO = new AuthDAO();
        RealNotes realNotes = new RealNotes();

        // 1. Authentification
        User ahmed = authDAO.authenticate("ahmed", "ahmed123", User.Role.STUDENT);
        User sara = authDAO.authenticate("sara", "sara123", User.Role.STUDENT);
        User prof = authDAO.authenticate("prof", "prof123", User.Role.PROFESSOR);
        User wrongRole = authDAO.authenticate("ahmed", "ahmed123", User.Role.PROFESSOR);

        if (ahmed == null || sara == null || prof == null || wrongRole != null) {
            throw new IllegalStateException("Échec de la vérification d'authentification MySQL.");
        }
        System.out.println("1. Authentification MySQL réussie pour Ahmed, Sara et Professeur (rôle invalide rejeté).");

        NotesService ahmedProxy = new ProxyNotes(realNotes, ahmed);
        NotesService profProxy = new ProxyNotes(realNotes, prof);

        // 2. Ahmed lit ses propres notes
        List<Note> ahmedNotes = ahmedProxy.getNotesForStudent(ahmed.getId());
        System.out.println("2. Notes d'Ahmed (" + ahmedNotes.size() + " matières) :");
        for (Note n : ahmedNotes) {
            System.out.println("   - " + n.getMatiere() + " -> " + n.getValeur() + "/20");
        }

        // 3. Ahmed tente de lire les notes de Sara -> bloqué
        try {
            ahmedProxy.getNotesForStudent(sara.getId());
            throw new IllegalStateException("Ahmed n'aurait pas dû voir les notes de Sara.");
        } catch (AccessDeniedException ex) {
            System.out.println("3. Lecture des notes de Sara par Ahmed bloquée : " + ex.getMessage());
        }

        // 4. Ahmed tente de modifier sa note -> bloqué
        Note designPatternsNote = ahmedNotes.stream()
                .filter(n -> "Design Patterns".equals(n.getMatiere()))
                .findFirst()
                .orElseThrow();
        double originalValue = designPatternsNote.getValeur();

        try {
            ahmedProxy.updateNote(designPatternsNote.getId(), 19.0);
            throw new IllegalStateException("Ahmed n'aurait pas dû pouvoir modifier sa note.");
        } catch (AccessDeniedException ex) {
            System.out.println("4. Modification par Ahmed bloquée : " + ex.getMessage());
        }

        // 5. Professeur consulte tous les étudiants, toutes les notes, et modifie la note d'Ahmed
        List<User> allStudents = profProxy.getAllStudents();
        List<Note> allNotes = profProxy.getAllNotes();
        System.out.println("5. Professeur consulte " + allStudents.size() + " étudiants et " + allNotes.size() + " notes.");

        boolean updated = profProxy.updateNote(designPatternsNote.getId(), 18.50);
        if (!updated) {
            throw new IllegalStateException("La mise à jour par le professeur a échoué.");
        }

        double updatedValue = ahmedProxy.getNotesForStudent(ahmed.getId()).stream()
                .filter(n -> n.getId() == designPatternsNote.getId())
                .findFirst()
                .orElseThrow()
                .getValeur();
        System.out.println("6. Note Design Patterns d'Ahmed après modification par le professeur : " + updatedValue + "/20");

        // Restauration de la note initiale pour garder les données de démonstration propres
        profProxy.updateNote(designPatternsNote.getId(), originalValue);
        System.out.println("7. Note restaurée à " + originalValue + "/20. Vérification terminée avec succès.");
    }
}
