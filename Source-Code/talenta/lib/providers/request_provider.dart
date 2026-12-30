import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/learn_request.dart';
import '../repositories/request_repository.dart';

class RequestProvider extends ChangeNotifier {
  RequestProvider({
    this.overrideStream,
  }) {
    _init();
  }

  RequestRepository? _repository;
  final Stream<List<LearnRequest>>? overrideStream;
  final StreamController<List<LearnRequest>> _controller =
      StreamController<List<LearnRequest>>.broadcast();
  StreamSubscription<List<LearnRequest>>? _sub;

  List<LearnRequest> _requests = const <LearnRequest>[];
  bool _isLoading = false;
  Object? _error;

  List<LearnRequest> get requests => _requests;
  Stream<List<LearnRequest>> get requestsStream => _controller.stream;
  bool get isLoading => _isLoading;
  Object? get error => _error;

  RequestRepository get _resolvedRepo => _repository ??= RequestRepository();

  void _init() {
    final Stream<List<LearnRequest>> source;
    if (overrideStream != null) {
      source = overrideStream!;
    } else if (Firebase.apps.isNotEmpty) {
      source = _resolvedRepo.watchRequests();
    } else {
      return;
    }

    _isLoading = true;
    _sub = source.listen(
      (List<LearnRequest> items) {
        _requests = items;
        _isLoading = false;
        _error = null;
        if (!_controller.isClosed) {
          _controller.add(items);
        }
        notifyListeners();
      },
      onError: (Object err) {
        _isLoading = false;
        _error = err;
        if (!_controller.isClosed) {
          _controller.addError(err);
        }
        notifyListeners();
      },
    );
  }

  LearnRequest? latestRequestForSkill({
    required String skillId,
    required String learnerUid,
  }) {
    if (skillId.isEmpty) return null;
    for (final LearnRequest req in _requests) {
      if (req.skillId == skillId &&
          (learnerUid.isEmpty || req.learnerUid == learnerUid)) {
        return req;
      }
    }
    return null;
  }

  Future<void> createRequest(LearnRequest request) async {
    if (Firebase.apps.isNotEmpty) {
      await _resolvedRepo.createRequest(request);
    }
  }

  Future<void> updateStatus({
    required LearnRequest request,
    required RequestStatus nextStatus,
    required String actorUid,
    required String actorName,
  }) async {
    if (Firebase.apps.isNotEmpty) {
      await _resolvedRepo.updateRequestStatus(
        request: request,
        nextStatus: nextStatus,
        actorUid: actorUid,
        actorName: actorName,
      );
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _controller.close();
    super.dispose();
  }
}

class RequestScope extends InheritedNotifier<RequestProvider> {
  const RequestScope({
    super.key,
    required RequestProvider requestProvider,
    required super.child,
  }) : super(notifier: requestProvider);

  static RequestProvider? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<RequestScope>()?.notifier;
  }

  static RequestProvider of(BuildContext context) {
    final RequestProvider? provider = maybeOf(context);
    assert(provider != null, 'No RequestScope found in widget tree');
    return provider!;
  }
}
