import 'package:flutter/foundation.dart';

import 'package:dayflow/data/server_list.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/portal_project.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/services/portal_service.dart';

/// Where the client portal stands: being checked, open, not for this account,
/// or not loaded.
enum PortalStatus { loading, open, notAClient, failed }

/// The client portal: what freelancers share with the signed-in user.
class PortalData {
  PortalData(this._service, ActivityService activities)
    : activities = ServerList(
        activities,
        name: 'activities',
        fetchAll: activities.fetchForPortal,
      );

  final PortalService _service;

  final status = ValueNotifier(PortalStatus.loading);
  final projects = ValueNotifier<List<PortalProject>>(const []);
  final ServerList<ClientActivity> activities;

  Listenable get changes => Listenable.merge([status, projects, activities]);

  PortalProject? projectById(String id) =>
      projects.value.where((project) => project.id == id).firstOrNull;

  /// Each time the portal opens: check the access, then load what is shared.
  Future<void> load() async {
    if (projects.value.isEmpty) status.value = PortalStatus.loading;
    try {
      if (!await _service.link()) {
        clear();
        status.value = PortalStatus.notAClient;
        return;
      }
      projects.value = await _service.fetchProjects();
      await activities.load();
      status.value = PortalStatus.open;
    } catch (e) {
      debugPrint('Loading the portal failed: $e');
      if (projects.value.isEmpty) status.value = PortalStatus.failed;
    }
  }

  void clear() {
    projects.value = const [];
    activities.clear();
    status.value = PortalStatus.loading;
  }

  void dispose() {
    status.dispose();
    projects.dispose();
    activities.dispose();
  }
}
