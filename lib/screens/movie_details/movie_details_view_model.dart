import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movieapp/core/movies_api_manager.dart';
import 'package:movieapp/core/states.dart';
import 'package:movieapp/core/user_api_manager.dart';
import 'package:movieapp/models/movie_model.dart';
import 'package:url_launcher/url_launcher.dart';

class MovieDetailsViewModel extends Cubit<States> {
  MovieDetailsViewModel() : super(InitState());
  MoviesApiManager moviesApiManager = MoviesApiManager();
  UserApiManager userApiManager = UserApiManager();
  Movie? movie;
  bool favourite = false;
  List<Movie> movies = [];

  getDetails(int movieId) async {
    try {
      emit(LoadingState());
      Map<String, dynamic> response;
      response = await moviesApiManager.getHttp(
        "movie_details.json",
        params: {"movie_id": movieId, 'with_images': true, 'with_cast': true},
      );
      if (response['status_message'] == "Query was successful") {
        movie = Movie.fromJson(response['data']['movie']);
        isFavourite(movieId);
        getSuggestions(movieId);
        emit(SucessState());
      }
    } on DioException catch (e) {
      emit(
        ErrorState(e.response?.data["message"].toString() ?? "Unknown error"),
      );
    }
  }

  getSuggestions(int movieId) async {
    try {
      emit(LoadingState());
      Map<String, dynamic> response;
      response = await moviesApiManager.getHttp(
        "movie_suggestions.json",
        params: {"movie_id": movieId},
      );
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

  Future<void> launch(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  //user api
  setFavourite(Movie movie) async {
    try {
      emit(LoadingState());
      Map<String, dynamic> response;
      response = await userApiManager.postHttp("favorites/add", {
        "movieId": movie.id.toString(),
        "name": movie.title,
        "rating": movie.rating,
        "imageURL": movie.mediumCoverImage,
        "year": movie.year.toString(),
      });
      if (response['message'] == "Added to favourite successfully") {
        favourite=true;
        emit(SucessState());
      }
    } on DioException catch (e) {
      emit(
        ErrorState(e.response?.data["message"].toString() ?? "Unknown error"),
      );
    }
  }

  //user api
  isFavourite(int movieId) async {
    try {
      emit(LoadingState());
      Map<String, dynamic> response;
      response = await userApiManager.getHttp("favorites/add/$movieId");
      if (response['message'] ==
          "Favourite status fetched successfully") {
        favourite = response['data'];
        emit(SucessState());
      }
    } on DioException catch (e) {
      emit(
        ErrorState(e.response?.data["message"].toString() ?? "Unknown error"),
      );
    }
  }

  removeFromFavourite(int movieId) async {
    try {
      emit(LoadingState());
      Map<String, dynamic> response;
      response = await userApiManager.deleteHttp("favorites/add/$movieId");
      if (response['message'] == "Removed from favourite successfully") {
        favourite = false;
        emit(SucessState());
      }
    } on DioException catch (e) {
      emit(
        ErrorState(e.response?.data["message"].toString() ?? "Unknown error"),
      );
    }
  }

  toggleFavourite() async {
    if(favourite==false){
      await setFavourite(movie!);
    } else{
      await removeFromFavourite(movie!.id);
    }
  }
}
