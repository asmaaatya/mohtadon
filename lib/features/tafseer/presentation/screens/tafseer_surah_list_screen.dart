import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/features/tafseer/presentation/bloc/tafseer_bloc.dart';
import 'package:mohtadon/features/tafseer/presentation/screens/surah_tafseer_screen.dart';

class TafseerSurahListScreen extends StatefulWidget {
  const TafseerSurahListScreen({super.key});

  @override
  State<TafseerSurahListScreen> createState() => _TafseerSurahListScreenState();
}

class _TafseerSurahListScreenState extends State<TafseerSurahListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return BlocProvider(
      create: (_) => TafseerBloc()..add(const TafseerSurahsLoaded()),
      child: Builder(
        builder: (context) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              appBar: AppBar(
                title: _showSearch
                    ? TextField(
                        controller: _searchController,
                        autofocus: true,
                        style: const TextStyle(color: Colors.white),
                        cursorColor: Colors.white,
                        decoration: const InputDecoration(
                          hintText: 'ابحث عن سورة...',
                          hintStyle: TextStyle(color: Colors.white70),
                          border: InputBorder.none,
                        ),
                        onChanged: (q) => context.read<TafseerBloc>().add(
                          TafseerSurahsSearched(q),
                        ),
                      )
                    : const Text('التفسير الميسّر'),
                actions: [
                  IconButton(
                    icon: Icon(_showSearch ? Icons.close : Icons.search),
                    onPressed: () {
                      setState(() {
                        _showSearch = !_showSearch;
                        if (!_showSearch) {
                          _searchController.clear();
                          context.read<TafseerBloc>().add(
                            const TafseerSurahsSearched(''),
                          );
                        }
                      });
                    },
                  ),
                ],
              ),
              body: BlocBuilder<TafseerBloc, TafseerState>(
                builder: (context, state) {
                  if (state.isLoadingSurahs) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.errorMessage != null) {
                    return Center(child: Text(state.errorMessage!));
                  }
                  if (state.filteredSurahs.isEmpty) {
                    return const Center(child: Text('لا توجد سور مطابقة'));
                  }

                  return ListView.separated(
                    padding: EdgeInsets.all(16.w),
                    itemCount: state.filteredSurahs.length,
                    separatorBuilder: (_, _) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      final surah = state.filteredSurahs[index];
                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          side: BorderSide(color: primary.withOpacity(0.14)),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 6.h,
                          ),
                          leading: Container(
                            width: 42.w,
                            height: 42.w,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: primary.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Text(
                              '${surah.id}',
                              style: TextStyle(
                                color: primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                            ),
                          ),
                          title: Text(
                            'سورة ${surah.name}',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${surah.revelationPlace} • ${surah.numberOfAyat} آية',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          trailing: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16.sp,
                            color: primary,
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    SurahTafseerScreen(surah: surah),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
