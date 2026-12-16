import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/sync/sync_service.dart';
import '../../core/utils/json_parsers.dart';
import 'cube_contract.dart';

class QaChecklistQuestion {
  final String id;
  final String question;
  final bool required;
  final String? referenceSpec;

  const QaChecklistQuestion({
    required this.id,
    required this.question,
    this.required = true,
    this.referenceSpec,
  });

  factory QaChecklistQuestion.fromJson(Map<String, dynamic> json) =>
      QaChecklistQuestion(
        id: json['id'] as String? ?? '',
        question: json['question'] as String? ?? '',
        required: json['required'] as bool? ?? true,
        referenceSpec: json['referenceSpec'] as String?,
      );
}

class QaChecklistModel {
  final String id;
  final String title;
  final String category;
  final String workItem;
  final List<QaChecklistQuestion> items;

  const QaChecklistModel({
    required this.id,
    required this.title,
    required this.category,
    required this.workItem,
    required this.items,
  });

  factory QaChecklistModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List? ?? [];
    return QaChecklistModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'general',
      workItem: json['workItem'] as String? ?? '',
      items: rawItems.map((i) => QaChecklistQuestion.fromJson(i)).toList(),
    );
  }
}

/// One answered checklist question on an inspection.
class QaResponse {
  final String itemId;
  final String question;
  final String result; // 'pass' | 'fail' | 'na'
  final String? remarks;
  final List<String> photos;

  const QaResponse({
    required this.itemId,
    required this.question,
    required this.result,
    this.remarks,
    this.photos = const [],
  });

  factory QaResponse.fromJson(Map<String, dynamic> json) => QaResponse(
        itemId: json['itemId'] as String? ?? '',
        question: json['question'] as String? ?? '',
        result: (json['result'] as String? ?? 'na').toLowerCase(),
        remarks: jsonStringOrNull(json['remarks']),
        photos: _urls(json['photos']),
      );
}

/// Photo links from a jsonb column: strings only.
List<String> _urls(Object? raw) =>
    raw is List ? raw.whereType<String>().where((u) => u.isNotEmpty).toList() : const [];

class QaInspectionItem {
  final String id;
  final String date;
  final String workItem;
  final String? location;
  final String? chainage;
  final String inspectedBy;
  final String overallResult; // 'passed', 'failed', 'conditional', 'draft'
  final int passCount;
  final int failCount;
  final int naCount;
  final bool ncrRaised;
  final String? remarks;
  final String? contractorRep;
  final String? engineerRep;

  /// Every answered question, in checklist order.
  final List<QaResponse> responses;

  /// Photos of the work inspected.
  final List<String> photos;

  const QaInspectionItem({
    required this.id,
    required this.date,
    required this.workItem,
    this.location,
    this.chainage,
    required this.inspectedBy,
    required this.overallResult,
    this.passCount = 0,
    this.failCount = 0,
    this.naCount = 0,
    this.ncrRaised = false,
    this.remarks,
    this.contractorRep,
    this.engineerRep,
    this.responses = const [],
    this.photos = const [],
  });

  factory QaInspectionItem.fromJson(Map<String, dynamic> json) =>
      QaInspectionItem(
        id: json['id'] as String? ?? '',
        date: json['date'] as String? ?? '',
        workItem: json['workItem'] as String? ?? '',
        location: json['location'] as String?,
        chainage: json['chainage'] as String?,
        inspectedBy: json['inspectedBy'] as String? ?? '',
        overallResult:
            (json['overallResult'] as String? ?? 'passed').toLowerCase(),
        passCount: jsonInt(json['passCount']) ?? 0,
        failCount: jsonInt(json['failCount']) ?? 0,
        naCount: jsonInt(json['naCount']) ?? 0,
        ncrRaised: json['ncrRaised'] as bool? ?? false,
        remarks: json['remarks'] as String?,
        contractorRep: jsonStringOrNull(json['contractorRep']),
        engineerRep: jsonStringOrNull(json['engineerRep']),
        responses: jsonList(json['responses'])
            .whereType<Map>()
            .map((r) => QaResponse.fromJson(Map<String, dynamic>.from(r)))
            .toList(),
        photos: _urls(json['photos']),
      );

  bool get isDraft => overallResult == 'draft';
}

class NcrItem {
  final String id;
  final String ncrNo;
  final String title;
  final String description;
  final String severity; // 'critical', 'major', 'minor'
  final String status; // 'open', 'under_review', 'closed', 'rejected'
  final String? date;
  final String? raisedBy;
  final String? location;
  final String? rootCause;
  final String? targetDate;
  final String? closedDate;
  final String? correctiveAction;

  /// The user id of whoever verified it; null until verified.
  final String? verifiedBy;
  final DateTime? verifiedAt;

  /// The defect, photographed when raised.
  final List<String> photos;

  /// The correction, photographed when closed.
  final List<String> closurePhotos;

  const NcrItem({
    required this.id,
    required this.ncrNo,
    required this.title,
    required this.description,
    required this.severity,
    required this.status,
    this.date,
    this.raisedBy,
    this.location,
    this.rootCause,
    this.targetDate,
    this.closedDate,
    this.correctiveAction,
    this.verifiedBy,
    this.verifiedAt,
    this.photos = const [],
    this.closurePhotos = const [],
  });

  factory NcrItem.fromJson(Map<String, dynamic> json) => NcrItem(
        id: json['id'] as String? ?? '',
        ncrNo: json['ncrNo'] as String? ?? 'NCR-XXXX',
        title: json['workItem'] as String? ?? '',
        description: json['description'] as String? ?? '',
        severity: (json['severity'] as String? ?? 'minor').toLowerCase(),
        status: (json['status'] as String? ?? 'open').toLowerCase(),
        date: jsonStringOrNull(json['date']),
        raisedBy: jsonStringOrNull(json['raisedBy']),
        location: jsonStringOrNull(json['location']),
        rootCause: jsonStringOrNull(json['rootCause']),
        targetDate: jsonStringOrNull(json['targetDate']),
        closedDate: jsonStringOrNull(json['closedDate']),
        correctiveAction: jsonStringOrNull(json['correctiveAction']),
        verifiedBy: jsonStringOrNull(json['verifiedBy']),
        verifiedAt: jsonDate(json['verifiedAt']),
        photos: _urls(json['photos']),
        closurePhotos: _urls(json['closurePhotos']),
      );

  /// Still to be put right: open, or verified and awaiting its close. A
  /// verified NCR used to read as closed here, green edge and all, because
  /// only 'open' counted.
  bool get isOpen => status == 'open' || status == 'under_review';

  bool get isVerified => verifiedBy != null && verifiedBy!.isNotEmpty;

  /// Major and critical NCRs are verified before the server will close them.
  bool get needsVerification => isOpen && !isVerified && (severity == 'major' || severity == 'critical');
}

/// A photo attached on the phone: uploaded, or kept on the device to go up
/// with the record once there is signal.
typedef QaPhoto = ({String? url, Map<String, String>? pending});

class QaState {
  final bool isLoading;
  final bool isSubmitting;
  final List<QaInspectionItem> inspections;
  final List<QaChecklistModel> checklists;
  final List<NcrItem> ncrs;
  final List<String> photoUrls;
  final List<Map<String, String>> pendingPhotos;
  final List<CubeTest> cubes;
  final CubeStats cubeStats;

  /// IS 456 acceptance by grade, over the whole register.
  final List<GradeAcceptance> cubeAcceptance;

  /// The site lab's CTM and its calibration; null when none is recorded.
  final LabCtm? labCtm;

  /// The cube register failed to load; the rest of QA may still have.
  final String? cubesError;
  final String? message;
  final String? error;

  const QaState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.inspections = const [],
    this.checklists = const [],
    this.ncrs = const [],
    this.photoUrls = const [],
    this.pendingPhotos = const [],
    this.cubes = const [],
    this.cubeStats = const CubeStats(),
    this.cubeAcceptance = const [],
    this.labCtm,
    this.cubesError,
    this.message,
    this.error,
  });

  QaState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<QaInspectionItem>? inspections,
    List<QaChecklistModel>? checklists,
    List<NcrItem>? ncrs,
    List<String>? photoUrls,
    List<Map<String, String>>? pendingPhotos,
    List<CubeTest>? cubes,
    CubeStats? cubeStats,
    List<GradeAcceptance>? cubeAcceptance,
    LabCtm? Function()? labCtm,
    String? Function()? cubesError,
    String? message,
    String? error,
  }) =>
      QaState(
        isLoading: isLoading ?? this.isLoading,
        isSubmitting: isSubmitting ?? this.isSubmitting,
        inspections: inspections ?? this.inspections,
        checklists: checklists ?? this.checklists,
        ncrs: ncrs ?? this.ncrs,
        photoUrls: photoUrls ?? this.photoUrls,
        pendingPhotos: pendingPhotos ?? this.pendingPhotos,
        cubes: cubes ?? this.cubes,
        cubeStats: cubeStats ?? this.cubeStats,
        cubeAcceptance: cubeAcceptance ?? this.cubeAcceptance,
        labCtm: labCtm == null ? this.labCtm : labCtm(),
        cubesError: cubesError == null ? this.cubesError : cubesError(),
        message: message,
        error: error,
      );
}

final qaProvider = StateNotifierProvider<QaNotifier, QaState>((ref) {
  final dio = ref.watch(dioProvider);
  final user = ref.watch(currentUserProvider);
  final syncService = ref.watch(syncServiceProvider.notifier);
  return QaNotifier(dio, user?.projectId, user?.name, syncService);
});

class QaNotifier extends StateNotifier<QaState> {
  final Dio _dio;
  final String? _projectId;
  final String? _userName;
  final SyncService _syncService;
  final ImagePicker _picker = ImagePicker();

  QaNotifier(this._dio, this._projectId, this._userName, this._syncService)
      : super(const QaState()) {
    init();
  }

  /// Takes or picks a photo and uploads it to the QA store. Offline, it is
  /// kept on the device (base64) to go up with the record, while [offlineRoom]
  /// allows. Null when the user cancelled; throws a message when it failed.
  Future<QaPhoto?> takePhoto(ImageSource source, {int offlineRoom = 6}) async {
    final XFile? file;
    try {
      file = await _picker.pickImage(source: source, imageQuality: 80, maxWidth: 1920);
    } catch (_) {
      throw 'The camera or gallery could not be opened.';
    }
    if (file == null) return null;
    final filename = 'qa_${DateTime.now().millisecondsSinceEpoch}.jpg';
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: filename),
      });
      // The QA store, not the diary's: /diary/upload leaves out the QA
      // engineer, so their photos were refused.
      final res = await _dio.post(ApiEndpoints.qaUpload, data: formData);
      final url = res.data is Map ? res.data['url'] as String? : null;
      if (url == null || url.isEmpty) throw 'The photo uploaded but returned no link.';
      return (url: url, pending: null);
    } on DioException catch (error) {
      if (shouldQueueOffline(error) && offlineRoom > 0) {
        final bytes = await file.readAsBytes();
        return (url: null, pending: {'filename': filename, 'mime': 'image/jpeg', 'data': base64Encode(bytes)});
      }
      throw dioErrorMessage(error, 'The photo could not be uploaded.');
    }
  }

  /// A photo for the inspection being filled in on the New check tab.
  Future<void> capturePhoto(ImageSource source) async {
    try {
      final photo = await takePhoto(source, offlineRoom: 6 - state.pendingPhotos.length);
      if (photo == null) return;
      if (photo.url != null) {
        state = state.copyWith(
          photoUrls: [...state.photoUrls, photo.url!],
          message: 'Photo attached to this inspection.',
        );
      } else {
        state = state.copyWith(
          pendingPhotos: [...state.pendingPhotos, photo.pending!],
          message: 'Photo saved on this device. It will upload with the inspection.',
        );
      }
    } catch (e) {
      state = state.copyWith(error: e is String ? e : 'The photo could not be uploaded.');
    }
  }

  /// Drops a photo from the inspection being filled in.
  void removeInspectionPhoto(int index) {
    final urls = state.photoUrls.length;
    if (index < urls) {
      state = state.copyWith(photoUrls: [...state.photoUrls]..removeAt(index));
    } else if (index - urls < state.pendingPhotos.length) {
      state = state.copyWith(pendingPhotos: [...state.pendingPhotos]..removeAt(index - urls));
    }
  }

  Future<void> init() async {
    state = state.copyWith(isLoading: true, error: null);
    if (_projectId == null || _projectId.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        error: 'Your project assignment is missing. Contact an administrator.',
      );
      return;
    }
    try {
      await Future.wait([
        fetchInspections(),
        fetchChecklists(),
        fetchNcrs(),
        // Its own error: a cube register that fails to load should not
        // hide the inspections and NCRs that did.
        fetchCubeTests(),
      ]);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state =
          state.copyWith(isLoading: false, error: 'Failed to load QA data: $e');
    }
  }

  Future<void> fetchInspections() async {
    final res = await _dio.get('/qa/inspections', queryParameters: {
      'projectId': _projectId,
    });
    final List raw = res.data is List ? res.data : [];
    final list = raw.map((i) => QaInspectionItem.fromJson(i)).toList();
    state = state.copyWith(inspections: list);
  }

  Future<void> fetchChecklists() async {
    final res = await _dio.get('/qa/checklists', queryParameters: {
      'projectId': _projectId,
    });
    final List raw = res.data is List ? res.data : [];
    final list = raw.map((i) => QaChecklistModel.fromJson(i)).toList();
    state = state.copyWith(checklists: list);
  }

  Future<void> fetchNcrs() async {
    final res = await _dio.get('/qa/ncrs', queryParameters: {
      'projectId': _projectId,
    });
    final List raw = res.data is List ? res.data : [];
    final list = raw.map((i) => NcrItem.fromJson(i)).toList();
    state = state.copyWith(ncrs: list);
  }

  /// Each fetch takes a ticket; an answer to an older one is dropped, so a slow
  /// refresh cannot put back the register as it was before a newer save.
  int _cubeFetch = 0;

  Future<void> fetchCubeTests() async {
    final ticket = ++_cubeFetch;
    try {
      // The CTM alongside: a lab register that fails to load hides only the
      // calibration line, never the cubes.
      final ctm = _dio
          .get(ApiEndpoints.qaEquipment, queryParameters: {'projectId': _projectId})
          .then((r) => LabCtm.site(r.data))
          .catchError((Object _) => null);
      final res = await _dio.get(ApiEndpoints.qaCubeTests, queryParameters: {'projectId': _projectId});
      final lab = await ctm;
      if (ticket != _cubeFetch) return;
      final data = res.data is Map ? Map<String, dynamic>.from(res.data as Map) : const <String, dynamic>{};
      final items = jsonList(data['items'])
          .whereType<Map>()
          .map((c) => CubeTest.fromJson(Map<String, dynamic>.from(c)))
          .toList();
      final stats = data['stats'] is Map ? CubeStats.fromJson(Map<String, dynamic>.from(data['stats'] as Map)) : const CubeStats();
      state = state.copyWith(
        cubes: items,
        cubeStats: stats,
        cubeAcceptance: acceptanceGrades(data),
        labCtm: () => lab,
        cubesError: () => null,
      );
    } on DioException catch (error) {
      if (ticket != _cubeFetch) return;
      state = state.copyWith(cubesError: () => dioErrorMessage(error, 'The cube register could not be loaded.'));
    }
  }

  /// Sends a write, or queues it on the phone when there is no signal.
  /// Returns null on success, else the reason it failed.
  Future<String?> _write(String method, String endpoint, Map<String, dynamic> payload,
      {required String fallback, String? offlineMessage}) async {
    state = state.copyWith(isSubmitting: true, error: null, message: null);
    try {
      await _dio.request(endpoint, data: payload, options: Options(method: method));
      state = state.copyWith(isSubmitting: false);
      return null;
    } on DioException catch (error) {
      if (offlineMessage != null && shouldQueueOffline(error)) {
        final queued = await _syncService.enqueue(endpoint: endpoint, method: method, payload: payload);
        state = state.copyWith(
          isSubmitting: false,
          message: queued ? offlineMessage : null,
          error: queued ? null : 'Could not save offline. Reconnect and try again.',
        );
        return queued ? null : 'Could not save offline. Reconnect and try again.';
      }
      final why = dioErrorMessage(error, fallback);
      state = state.copyWith(isSubmitting: false, error: why);
      return why;
    } catch (_) {
      state = state.copyWith(isSubmitting: false, error: fallback);
      return fallback;
    }
  }

  /// Records a cast set of cubes. Null on success, else why not.
  Future<String?> castCubes(Map<String, dynamic> payload) async {
    if (_projectId == null || _projectId.isEmpty) return 'Your project assignment is missing.';
    final why = await _write('POST', ApiEndpoints.qaCubeTests, {...payload, 'projectId': _projectId},
        fallback: 'The cubes could not be recorded.',
        offlineMessage: 'Saved offline. The cube set will sync once connected.');
    if (why == null) {
      state = state.copyWith(message: state.message ?? 'Cube set ${payload['sampleCode']} recorded.');
      await fetchCubeTests();
    }
    return why;
  }

  /// Records the 7-day or 28-day crushing loads. Null on success, else why not.
  Future<String?> recordCubeBreak(String cubeId, String age, Map<String, dynamic> payload) async {
    final why = await _write('POST', '${ApiEndpoints.qaCubeTests}/$cubeId/break-$age', payload,
        fallback: 'The break could not be recorded.',
        offlineMessage: 'Saved offline. The break will sync once connected.');
    if (why == null) {
      state = state.copyWith(message: state.message ?? (age == '7d' ? '7-day break recorded.' : '28-day break recorded.'));
      await fetchCubeTests();
    }
    return why;
  }

  /// The register's own entries for a set: S.No, cube weights, and the KIPL
  /// and UEED signatures. None of them changes a strength or a verdict.
  /// Null on success, else why not.
  Future<String?> updateCubeRegister(String cubeId, Map<String, dynamic> payload) async {
    final why = await _write('PATCH', '${ApiEndpoints.qaCubeTests}/$cubeId', payload,
        fallback: 'The register entry could not be saved.',
        offlineMessage: 'Saved offline. The register entry will sync once connected.');
    if (why == null) {
      state = state.copyWith(message: state.message ?? 'Register entry saved.');
      await fetchCubeTests();
    }
    return why;
  }

  /// Verifies an NCR: the step a major or critical one needs before its
  /// close. Online only: whoever verifies has to see the result. Null on
  /// success, else why not.
  Future<String?> verifyNcr(String ncrId) async {
    final why = await _write('PATCH', '/qa/ncrs/$ncrId/verify', const {}, fallback: 'The NCR could not be verified.');
    if (why == null) {
      await fetchNcrs();
      state = state.copyWith(message: 'NCR verified. Someone other than you records the correction.');
    }
    return why;
  }

  Future<bool> submitInspection(Map<String, dynamic> payload) async {
    state = state.copyWith(isSubmitting: true, error: null, message: null);
    if (_projectId == null || _projectId.isEmpty) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Your project assignment is missing. Contact an administrator.',
      );
      return false;
    }
    try {
      if (!payload.containsKey('projectId')) {
        payload['projectId'] = _projectId;
      }
      payload['inspectedBy'] = _userName ?? 'Field QA Engineer';
      payload['submitted'] = true;
      payload['photos'] = state.photoUrls;
      if (state.pendingPhotos.isNotEmpty) {
        payload['pendingPhotos'] = state.pendingPhotos;
      }

      await _dio.post('/qa/inspections', data: payload);
      state = state.copyWith(
        isSubmitting: false,
        photoUrls: const [],
        pendingPhotos: const [],
        message: 'QA inspection report submitted successfully!',
      );
      await fetchInspections();
      return true;
    } on DioException catch (error) {
      if (shouldQueueOffline(error)) {
        final queued = await _syncService.enqueue(
          endpoint: '/qa/inspections',
          payload: payload,
        );
        if (!queued) {
          state = state.copyWith(
              isSubmitting: false,
              error:
                  'Could not save offline — you may have been signed out. Reconnect and try again.');
          return false;
        }
        // The queued request keeps its photos; the next inspection must not.
        state = state.copyWith(
          isSubmitting: false,
          photoUrls: const [],
          pendingPhotos: const [],
          message: 'Saved offline. Will sync automatically once connected.',
        );
        return true;
      }
      state = state.copyWith(
        isSubmitting: false,
        error: dioErrorMessage(error, 'Failed to submit the inspection.'),
      );
      return false;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: 'Failed: $e');
      return false;
    }
  }

  Future<bool> createNcr(Map<String, dynamic> payload) async {
    state = state.copyWith(isSubmitting: true, error: null, message: null);
    if (_projectId == null || _projectId.isEmpty) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Your project assignment is missing. Contact an administrator.',
      );
      return false;
    }
    try {
      if (!payload.containsKey('projectId')) {
        payload['projectId'] = _projectId;
      }
      payload['raisedBy'] = _userName ?? 'Field QA Engineer';

      await _dio.post('/qa/ncrs', data: payload);
      state = state.copyWith(
        isSubmitting: false,
        message: 'Non-Conformance Report (NCR) raised successfully!',
      );
      await fetchNcrs();
      return true;
    } on DioException catch (error) {
      if (shouldQueueOffline(error)) {
        final queued = await _syncService.enqueue(
          endpoint: '/qa/ncrs',
          payload: payload,
        );
        if (!queued) {
          state = state.copyWith(
              isSubmitting: false,
              error:
                  'Could not save offline — you may have been signed out. Reconnect and try again.');
          return false;
        }
        state = state.copyWith(
          isSubmitting: false,
          message: 'Saved offline. NCR will sync once connected.',
        );
        return true;
      }
      state = state.copyWith(
        isSubmitting: false,
        error: dioErrorMessage(error, 'Failed to create the NCR.'),
      );
      return false;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: 'Failed: $e');
      return false;
    }
  }

  /// Closes an NCR with what was done and photos of the correction.
  Future<bool> closeNcr(String ncrId, String correctiveAction,
      {String? rootCause, List<QaPhoto> photos = const []}) async {
    if (correctiveAction.trim().isEmpty) {
      state = state.copyWith(error: 'Corrective action is required to close an NCR.');
      return false;
    }
    final payload = <String, dynamic>{
      'correctiveAction': correctiveAction.trim(),
      if (rootCause != null && rootCause.trim().isNotEmpty) 'rootCause': rootCause.trim(),
      'closurePhotos': [for (final p in photos) if (p.url != null) p.url],
      if (photos.any((p) => p.pending != null)) 'pendingPhotos': [for (final p in photos) if (p.pending != null) p.pending],
    };
    final why = await _write('PATCH', '/qa/ncrs/$ncrId/close', payload,
        fallback: 'Failed to close the NCR.', offlineMessage: 'Saved offline. NCR close will sync once connected.');
    if (why != null) return false;
    if (state.message == null) {
      await fetchNcrs();
      state = state.copyWith(message: 'NCR closed with corrective action recorded.');
    }
    return true;
  }
}
