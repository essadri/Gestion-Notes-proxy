package studentnotes.model;

import java.io.Serializable;

/**
 * Représente une note d'un étudiant dans une matière donnée.
 */
public class Note implements Serializable {

    private static final long serialVersionUID = 1L;

    private final int id;
    private final int studentId;
    private final String studentName;
    private final String studentCne;
    private final String matiere;
    private final double valeur;

    public Note(int id, int studentId, String studentName, String studentCne, String matiere, double valeur) {
        this.id = id;
        this.studentId = studentId;
        this.studentName = studentName;
        this.studentCne = studentCne;
        this.matiere = matiere;
        this.valeur = valeur;
    }

    public int getId() {
        return id;
    }

    public int getStudentId() {
        return studentId;
    }

    public String getStudentName() {
        return studentName;
    }

    public String getStudentCne() {
        return studentCne;
    }

    public String getMatiere() {
        return matiere;
    }

    public double getValeur() {
        return valeur;
    }
}
