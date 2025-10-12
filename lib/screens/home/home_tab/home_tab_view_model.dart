import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movieapp/core/movies_api_manager.dart';
import 'package:movieapp/core/states.dart';
import '../../../models/movie_model.dart';

class HomeTabViewModel extends Cubit<States> {
  HomeTabViewModel() : super(InitState());
  MoviesApiManager apimanager = MoviesApiManager();
  List<Movie>? movies = [];
  List<Movie>? actionMovies = [];
  List<Movie>? comedyMovies = [];
  List<Movie>? romanceMovies = [];
  List<Movie>? dramaMovies = [];

  getMovies() async {
    try {
      emit(LoadingState());
      Map<String, dynamic> response;
      response = await apimanager.getHttp("list_movies.json");
      if (response['status_message'] == "Query was successful") {
        final moviesJson = response['data']['movies'] as List<dynamic>;
        movies = moviesJson.map((item) => Movie.fromJson(item)).toList();
        emit(SucessState());
      }
    } on DioException catch (e) {
      emit(
        ErrorState(e.response?.data["message"].toString() ?? "Unknown error"),
      );
    }
  }

  getMoviesByGenre(String genre) async {
    try {
      emit(LoadingState());
      Map<String, dynamic> response;
      response = await apimanager.getHttp(
        "list_movies.json",
        params: {'genre': genre},
      );
      if (response['status_message'] == "Query was successful") {
        final moviesJson = response['data']['movies'] as List<dynamic>;
        List<Movie> newMovies = [];
        newMovies = moviesJson.map((item) => Movie.fromJson(item)).toList();
        if (genre == 'action') {
          actionMovies = newMovies;
        } else if (genre == 'drama') {
          dramaMovies = newMovies;
        } else if (genre == 'romance') {
          romanceMovies = newMovies;
        } else {
          comedyMovies = newMovies;
        }

        emit(SucessState());
      }
    } on DioException catch (e) {
      emit(
        ErrorState(e.response?.data["message"].toString() ?? "Unknown error"),
      );
    }
  }
}
