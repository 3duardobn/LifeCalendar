// SPDX-License-Identifier: GPL-3.0-only

import 'package:vector_math/vector_math_64.dart' as vm;

void main() {
  final m = vm.Matrix4.identity()..scaleByDouble(0.9048, 0.9048, 1, 1);
  print('storage: ${m.storage.take(6).toList()}');
  print('maxScaleOnAxis: ${m.getMaxScaleOnAxis()}');
}
