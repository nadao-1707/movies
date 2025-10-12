import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movieapp/core/states.dart';
import 'package:movieapp/models/movie_model.dart';
import 'package:movieapp/screens/home/search_tab/search_tab_view_model.dart';
import 'package:movieapp/screens/movie_details/movie_details.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> with AutomaticKeepAliveClientMixin{
  @override
  Widget build(BuildContext context) {
    super.build(context);
    final TextEditingController searchController = TextEditingController();

    return BlocProvider(
      create: (_) => SearchTabViewModel(),
      child: BlocBuilder<SearchTabViewModel, States>(
        builder: (context, state) {
          final viewModel = context.read<SearchTabViewModel>();

          return Scaffold(
            backgroundColor: const Color(0xff121312),
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.h),
                    Container(
                      height: 55.h,
                      decoration: BoxDecoration(
                        color: const Color(0xff282A28),
                        borderRadius: BorderRadius.circular(15.r),
                      ),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          context.read<SearchTabViewModel>().searchMovies(
                            value,
                          );
                        },
                        style: TextStyle(color: Colors.white, fontSize: 16.sp),
                        decoration: InputDecoration(
                          hintText: 'Search',
                          hintStyle: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                          ),
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(12.w),
                            child: Image.asset(
                              'assets/icons/search.png',
                              width: 17.w,
                              height: 17.h,
                              color: Colors.white,
                            ),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 30.h),

                    if (state is LoadingState)
                      const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xffF6BD00),
                        ),
                      ),

                    if (state is ErrorState)
                      Center(
                        child: Text(
                          state.message,
                          style: TextStyle(color: Colors.red, fontSize: 16.sp),
                        ),
                      ),

                    Expanded(
                      child: _buildContent(
                        context,
                        state,
                        viewModel,
                        searchController.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    States state,
    SearchTabViewModel viewModel,
    String query,
  ) {
    if (state is InitState && viewModel.searchResults.isEmpty) {
      return _buildDefaultContent();
    } else if (state is SucessState && viewModel.searchResults.isNotEmpty) {
      return _buildSearchResults(context, viewModel.searchResults);
    } else if (state is ErrorState && viewModel.searchResults.isEmpty) {
      return Center(
        child: Text(
          'No results found for "$query"',
          style: TextStyle(color: Colors.grey[400], fontSize: 16.sp),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildDefaultContent() {
    return Center(
      child: Image.asset('assets/icons/empty.png', width: 150.w, height: 150.h),
    );
  }

  Widget _buildSearchResults(BuildContext context, List<Movie> results) {
    return GridView.builder(
      padding: EdgeInsets.only(bottom: 20.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15.w,
        mainAxisSpacing: 15.h,
        childAspectRatio: 0.7,
      ),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final movie = results[index];
        return _buildMovieCard(context, movie);
      },
    );
  }

  Widget _buildMovieCard(BuildContext context, Movie movie) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          MovieDetails.routeName,
          arguments: movie.id,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: const Color(0xff282A28),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Image.network(
            movie.mediumCoverImage,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder:
                (_, __, ___) => Container(
                  color: Colors.grey[800],
                  child: Icon(
                    Icons.movie,
                    color: Colors.grey[400],
                    size: 40.sp,
                  ),
                ),
          ),
        ),
      ),
    );
  }
  
  @override
  bool get wantKeepAlive => true;
}
