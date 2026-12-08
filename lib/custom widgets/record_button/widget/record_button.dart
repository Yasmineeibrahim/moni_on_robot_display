import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/record_button/cubit/record_button_cubit.dart';
import 'package:moni_on_robot_display/custom widgets/record_button/cubit/record_button_state.dart';

class RecordButton extends StatelessWidget {
  final VoidCallback? onCompleted;
  final double size;
  final bool enabled;
  final Duration holdDuration;

  const RecordButton({
    super.key,
    this.onCompleted,
    this.size = 120,
    this.enabled = true,
    this.holdDuration = const Duration(milliseconds: 1800),
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RecordButtonCubit(
        size: size,
        holdDuration: holdDuration,
        enabled: enabled,
        onCompleted: onCompleted,
      ),
      child: Builder(builder: (context) {
        final RecordButtonCubit cubit = context.read<RecordButtonCubit>();
        // keep the cubit in step with what the parent passes in
        cubit.onCompleted = onCompleted;
        if (cubit.state.enabled != enabled) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!cubit.isClosed) cubit.setEnabled(enabled);
          });
        }

        void start() {
          final box = context.findRenderObject() as RenderBox?;
          if (box == null || !box.hasSize) return;
          cubit.start(
            screen: MediaQuery.sizeOf(context),
            center: box.localToGlobal(box.size.center(Offset.zero)),
            unit: (box.localToGlobal(Offset(box.size.width, 0)) -
                        box.localToGlobal(Offset.zero))
                    .distance /
                box.size.width,
          );
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => start(),
          onTapUp: (_) => cubit.release(),
          onTapCancel: cubit.release,
          child: Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.red, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.red.withValues(alpha: 0.5),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: BlocBuilder<RecordButtonCubit, RecordButtonState>(
              buildWhen: (a, b) =>
                  a.progress != b.progress || a.maxScale != b.maxScale,
              builder: (context, state) => Transform.scale(
                scale: state.scale,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.red,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
