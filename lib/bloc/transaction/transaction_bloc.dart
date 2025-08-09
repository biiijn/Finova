import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:financetracker/model/transaction.dart';
import 'package:financetracker/services/db_service.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  TransactionBloc() : super(TransactionInitial()) {
    on<LoadTransactions>((event, emit) async {
      emit(TransactionLoading());
      final txns = await DBService.getTransactions();
      emit(TransactionLoaded(txns));
    });

    on<AddTransaction>((event, emit) async {
      await DBService.insertTransaction(event.txn);
      add(LoadTransactions());
    });

    on<UpdateTransaction>((event, emit) async {
      await DBService.updateTransaction(event.txn);
      add(LoadTransactions());
    });

    on<DeleteTransaction>((event, emit) async {
      await DBService.deleteTransaction(event.id);
      add(LoadTransactions());
    });
  }
}
