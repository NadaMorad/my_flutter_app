import 'package:flutter_bloc/flutter_bloc.dart';
import 'home_event.dart';
import 'home_state.dart';
import '../data/book_repository.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final BookRepository repository;

  HomeBloc(this.repository) : super(HomeInitial()) {
    on<LoadBooks>((event, emit) {
      try {
        final booksStream = repository.getBooks();
        emit(HomeLoaded(booksStream));
      } catch (e) {
        emit(HomeError(e.toString()));
      }
    });

    on<AddBook>((event, emit) async {
      try {
        await repository.addBook(event.title, event.author);
      } catch (e) {
        emit(HomeError(e.toString()));
      }
    });
  }
}
