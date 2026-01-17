import 'dart:async';

import 'package:bloc/bloc.dart';

abstract class BaseBloc<Event, State> extends Bloc<Event, State> {
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  BaseBloc(super.initialState);

  void trackSubscription(StreamSubscription<dynamic> subscription) {
    _subscriptions.add(subscription);
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    return super.close();
  }
}