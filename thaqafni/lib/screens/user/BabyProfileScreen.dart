import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/user/growth_bloc.dart';
import 'GrowthTab.dart';
import 'VaccinesTab.dart';

class BabyProfileScreen extends StatefulWidget {

  final String babyId;

  const BabyProfileScreen({
    super.key,
    required this.babyId,
  });

  @override
  State<BabyProfileScreen> createState() => _BabyProfileScreenState();
}

class _BabyProfileScreenState extends State<BabyProfileScreen> {

  @override
  void initState() {
    super.initState();

    context.read<GrowthBloc>()
        .add(WatchGrowthHistoryEvent(widget.babyId));
  }

  @override
  Widget build(BuildContext context) {

    return DefaultTabController(
      length: 2,

      child: Scaffold(

        appBar: AppBar(
          title: const Text("ملف الطفل"),

          bottom: const TabBar(
            tabs: [

              Tab(
                icon: Icon(Icons.show_chart),
                text: "النمو",
              ),

              Tab(
                icon: Icon(Icons.vaccines),
                text: "اللقاحات",
              ),
            ],
          ),
        ),

        body: BlocBuilder<GrowthBloc, GrowthState>(
          builder: (context, state) {

            if (state is GrowthLoaded) {

              return TabBarView(
                children: [

                  GrowthTab(
                    baby: state.baby,
                    records: state.records,
                  ),

                  VaccinesTab(
                    babyId: widget.babyId,
                  ),
                ],
              );
            }

            if (state is GrowthError) {
              return Center(child: Text(state.error));
            }

            return const Center(
              child: CircularProgressIndicator(),
            );
          },
        ),
      ),
    );
  }
}