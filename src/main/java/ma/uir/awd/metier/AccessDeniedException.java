package ma.uir.awd.metier;

public class AccessDeniedException extends BusinessException {
    public AccessDeniedException() { super("Accès refusé."); }
}
