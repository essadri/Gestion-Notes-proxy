package studentnotes.proxy;

/**
 * Exception levée par ProxyNotes lorsqu'un utilisateur tente une opération non autorisée.
 */
public class AccessDeniedException extends RuntimeException {

    private static final long serialVersionUID = 1L;

    public AccessDeniedException(String message) {
        super(message);
    }
}
