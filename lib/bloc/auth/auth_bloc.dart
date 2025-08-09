import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../services/authservice.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<AppStarted>((event, emit) async {
      emit(AuthLoading());
      final isLoggedIn = await AuthService.isLoggedIn();
      emit(isLoggedIn ? Authenticated() : Unauthenticated());
    });

    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      final success = await AuthService.loginUser(event.email, event.password);
      emit(success ? Authenticated() : AuthFailure("Invalid credentials"));
    });

    on<RegisterRequested>((event, emit) async {
      emit(AuthLoading());
      await AuthService.registerUser(event.email, event.password, event.username);
      emit(Authenticated());
    });
  }
}
