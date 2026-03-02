import 'package:ferry/ferry.dart';
import 'package:flutter/widgets.dart';
import 'package:sentry/sentry.dart';

extension StreamNullable<T> on Stream<T?> {
  ///Returns a stream of the non-null values from this stream
  Stream<T> whereNotNull() async* {
    await for (final element in this) {
      if (element != null) {
        yield element;
      }
    }
  }
}

extension StreamDistinct<TData, TVars>
    on Stream<OperationResponse<TData, TVars>> {
  ///Returns a stream of the unique data from the response, throwing an error if there is one
  Stream<TData> distinct_data() {
    return map((event) => event.data_or_throw()).distinct();
  }

  //returns the first item returned. Only do this if you want to ignore updates.
  Future<TData> get distinct_first => distinct_data().first;
}

extension ResponseUtil<Data, Vars> on OperationResponse<Data, Vars> {
  Data data_or_throw() {
    if (graphqlErrors?.isNotEmpty == true) {
      Sentry.captureException(graphqlErrors![0]);
      debugPrint(graphqlErrors.toString());
      throw graphqlErrors![0];
    }
    if (linkException != null) {
      Sentry.captureException(linkException!);
      debugPrint(linkException.toString());
      throw linkException!;
    }
    return data!;
  }
}
