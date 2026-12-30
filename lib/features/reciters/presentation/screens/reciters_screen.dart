import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/features/reciters/presentation/bloc/reciters_bloc.dart';
import 'package:mohtadon/features/reciters/presentation/screens/reciter_surahs_screen.dart';

class RecitersScreen extends StatefulWidget {
  const RecitersScreen({super.key});

  @override
  State<RecitersScreen> createState() => _RecitersScreenState();
}

class _RecitersScreenState extends State<RecitersScreen> {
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
      create: (_) => RecitersBloc()..add(const RecitersRequested()),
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
                          hintText: 'ابحث عن قارئ...',
                          hintStyle: TextStyle(color: Colors.white70),
                          border: InputBorder.none,
                        ),
                        onChanged: (q) => context.read<RecitersBloc>().add(
                          RecitersSearched(q),
                        ),
                      )
                    : const Text('القرّاء'),
                actions: [
                  IconButton(
                    icon: Icon(_showSearch ? Icons.close : Icons.search),
                    onPressed: () {
                      setState(() {
                        _showSearch = !_showSearch;
                        if (!_showSearch) {
                          _searchController.clear();
                          context.read<RecitersBloc>().add(
                            const RecitersSearched(''),
                          );
                        }
                      });
                    },
                  ),
                ],
              ),
              body: BlocBuilder<RecitersBloc, RecitersState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.errorMessage != null) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.wifi_off_rounded,
                              size: 52.sp,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              state.errorMessage!,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 16.h),
                            ElevatedButton(
                              onPressed: () => context.read<RecitersBloc>().add(
                                const RecitersRequested(forceRefresh: true),
                              ),
                              child: const Text('إعادة المحاولة'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (state.filteredReciters.isEmpty) {
                    return const Center(child: Text('لا يوجد قرّاء مطابقون'));
                  }

                  return ListView.separated(
                    padding: EdgeInsets.all(16.w),
                    itemCount: state.filteredReciters.length,
                    separatorBuilder: (_, _) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      final reciter = state.filteredReciters[index];
                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          side: BorderSide(color: primary.withOpacity(0.15)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ExpansionTile(
                          leading: CircleAvatar(
                            backgroundColor: primary.withOpacity(0.12),
                            foregroundColor: primary,
                            child: Text(
                              reciter.letter.isNotEmpty
                                  ? reciter.letter
                                  : reciter.name.substring(0, 1),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                          title: Text(
                            reciter.name,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${reciter.moshafs.length} مصحف',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          children: reciter.moshafs.map((moshaf) {
                            return ListTile(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 24.w,
                                vertical: 2.h,
                              ),
                              leading: Icon(
                                Icons.library_music_outlined,
                                color: primary,
                                size: 20.sp,
                              ),
                              title: Text(
                                moshaf.name,
                                style: TextStyle(fontSize: 14.sp),
                              ),
                              subtitle: Text(
                                '${moshaf.surahTotal} سورة',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              trailing: Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 14.sp,
                                color: primary,
                              ),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        ReciterSurahsScreen(moshaf: moshaf),
                                  ),
                                );
                              },
                            );
                          }).toList(),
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
