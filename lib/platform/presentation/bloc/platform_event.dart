// platform_event.dart

import 'package:equatable/equatable.dart';

abstract class PlatformEvent extends Equatable {
  const PlatformEvent();

  @override
  List<Object> get props => [];
}

class LoadPlatformEvent extends PlatformEvent {
  const LoadPlatformEvent();

  @override
  List<Object> get props => [];
}

class SubscribeAppEvent extends PlatformEvent {
  final String appName;
  SubscribeAppEvent(this.appName);

  @override
  List<Object> get props => [appName];
}

class UnsubscribeAppEvent extends PlatformEvent {
  final String appName;
  UnsubscribeAppEvent(this.appName);

  @override
  List<Object> get props => [appName];
}
