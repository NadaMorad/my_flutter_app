import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadBooks extends HomeEvent {}

class AddBook extends HomeEvent {
  final String title;
  final String author;

  AddBook(this.title, this.author);

  @override
  List<Object?> get props => [title, author];
}
