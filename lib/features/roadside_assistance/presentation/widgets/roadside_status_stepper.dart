import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';

class RoadsideStatusStepper extends StatelessWidget {
  const RoadsideStatusStepper({
    super.key,
    required this.steps,
    required this.currentStep,
    this.isVertical = false,
  });

  final List<String> steps;
  final int currentStep;
  final bool isVertical;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();

    final activeStep = currentStep.clamp(0, steps.length - 1);
    return isVertical
        ? _buildVerticalStepper(activeStep)
        : _buildHorizontalStepper(activeStep);
  }

  Widget _buildHorizontalStepper(int activeStep) {
    final muted = AppThemeDark.textColor.withValues(alpha: 0.32);
    final accent = AppThemeDark.focusAndButtonColor;

    return Column(
      children: [
        Row(
          children: [
            for (var index = 0; index < steps.length; index++) ...[
              _StepIndicator(
                index: index,
                activeStep: activeStep,
                isCurrent: index == activeStep,
              ),
              if (index < steps.length - 1)
                Expanded(
                  child: Container(
                    height: 2,
                    color: index < activeStep ? accent : muted,
                  ),
                ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < steps.length; index++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Text(
                    steps[index],
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: index <= activeStep
                          ? AppThemeDark.textColor
                          : AppThemeDark.textColor.withValues(alpha: 0.5),
                      fontSize: 11,
                      fontWeight: index == activeStep
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildVerticalStepper(int activeStep) {
    final muted = AppThemeDark.textColor.withValues(alpha: 0.32);
    final accent = AppThemeDark.focusAndButtonColor;

    return Column(
      children: [
        for (var index = 0; index < steps.length; index++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  _StepIndicator(
                    index: index,
                    activeStep: activeStep,
                    isCurrent: index == activeStep,
                  ),
                  if (index < steps.length - 1)
                    Container(
                      width: 2,
                      height: 28,
                      color: index < activeStep ? accent : muted,
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  steps[index],
                  style: TextStyle(
                    color: index <= activeStep
                        ? AppThemeDark.textColor
                        : AppThemeDark.textColor.withValues(alpha: 0.5),
                    fontSize: 13,
                    fontWeight: index == activeStep
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({
    required this.index,
    required this.activeStep,
    required this.isCurrent,
  });

  final int index;
  final int activeStep;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final isComplete = index < activeStep;
    final accent = AppThemeDark.focusAndButtonColor;
    final muted = AppThemeDark.textColor.withValues(alpha: 0.32);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isComplete
            ? accent
            : isCurrent
            ? accent.withValues(alpha: 0.16)
            : AppThemeDark.itemColor,
        border: Border.all(
          color: isComplete || isCurrent ? accent : muted,
          width: isCurrent ? 2 : 1,
        ),
      ),
      child: Center(
        child: isComplete
            ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
            : isCurrent
            ? Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              )
            : Text(
                '${index + 1}',
                style: TextStyle(color: muted, fontSize: 10),
              ),
      ),
    );
  }
}
