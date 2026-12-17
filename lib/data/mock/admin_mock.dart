const Set<String> adminUserIds = {
  '78',
};

bool isLocalAdmin(String userId) => adminUserIds.contains(userId);
