import 'package:flutter/foundation.dart';

class Assert {
  const Assert(bool test, [Object? message]) : assert(test, message);
}

//Assert something when doing a release build
class ReleaseAssert extends Assert {
  const ReleaseAssert(bool test, [Object? message])
      : super(test || !kReleaseMode, message);
}
