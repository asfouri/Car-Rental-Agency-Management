package ma.uir.awd.dao;

import java.util.function.Supplier;

public interface ITransactionDao {
    <T> T inTransaction(Supplier<T> task);
}
