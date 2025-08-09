part of 'transaction_bloc.dart';

abstract class TransactionEvent extends Equatable {
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class LoadTransactions extends TransactionEvent{}
class AddTransaction extends TransactionEvent {
  final TransactionModel txn;
  AddTransaction(this.txn);

  @override
  // TODO: implement props
  List<Object?> get props => [txn];
}

class UpdateTransaction extends TransactionEvent {
  final TransactionModel txn;

  UpdateTransaction(this.txn);

  @override
  List<Object?> get props => [txn];
}

class DeleteTransaction extends TransactionEvent {
  final int id;
  DeleteTransaction(this.id);

  @override
  // TODO: implement props
  List<Object?> get props => [id];
}
