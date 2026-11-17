package ma.uir.awd.metier;

import ma.uir.awd.dao.DataConstraintException;
import ma.uir.awd.dao.ITransactionDao;
import java.util.function.Supplier;

abstract class TransactionalMetier {
    private final ITransactionDao transactions;

    protected TransactionalMetier(ITransactionDao transactions) {
        this.transactions = transactions;
    }

    protected <T> T inTransaction(Supplier<T> task) {
        return inTransaction(task, "Cette valeur existe déjà ou l’élément est lié à d’autres données.");
    }

    protected <T> T inTransaction(Supplier<T> task, String constraintMessage) {
        try {
            return transactions.inTransaction(task);
        } catch (DataConstraintException ex) {
            throw new BusinessException(constraintMessage);
        }
    }
}
