part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class AppStarted extends AuthEvent{}
class LoginRequested extends AuthEvent{
  final String email;
  final String password;
  LoginRequested(this.email, this.password);

  @override
  // TODO: implement props
  List<Object?> get props => [email, password];
}

class RegisterRequested extends AuthEvent{
  final String email;
  final String password;
  final String username;
  RegisterRequested(this.email, this.password, this.username);
  @override
  // TODO: implement props
  List<Object?> get props => [email, password, username];
}

class LogoutRequested extends AuthEvent{}
