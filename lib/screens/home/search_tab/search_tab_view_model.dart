import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movieapp/core/movies_api_manager.dart';
import 'package:movieapp/core/states.dart';
import 'package:movieapp/models/movie_model.dart';
import 'package:dio/dio.dart';

class SearchTabViewModel extends Cubit<States> {
  SearchTabViewModel() : super(InitState());

  final MoviesApiManager _apiManager = MoviesApiManager();
  List<Movie> searchResults = [];
  String errorMessage = '';

  Future<void> searchMovies(String query) async {
    if (query.isEmpty) {
      searchResults = [];
      errorMessage = '';
      emit(InitState());
      return;
    }

    emit(LoadingState());

    try {
      final response = await _apiManager.getHttp(
        "list_movies.json",
        params: {"query_term": query, "limit": "20"},
      );

      if (response['status'] == 'ok') {
        final moviesData = response['data']['movies'];
        if (moviesData != null) {
          searchResults =
              (moviesData as List<dynamic>)
                  .map((movieJson) => Movie.fromJson(movieJson))
                  .toList();
          emit(SucessState());
        } else {
          searchResults = [];
          emit(ErrorState("No movies found"));
        }
      } else {
        errorMessage = response['status_message'] ?? 'Search failed';
        emit(ErrorState(errorMessage));
      }
    } on DioException catch (e) {
      errorMessage = e.response?.data["message"] ?? "Network error";
      emit(ErrorState(errorMessage));
    } catch (e) {
      errorMessage = e.toString();
      emit(ErrorState(errorMessage));
    }
  }
}
