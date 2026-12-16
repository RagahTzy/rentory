// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LoginData _$LoginDataFromJson(Map<String, dynamic> json) => _LoginData(
  user: MolaUser.fromJson(json['user'] as Map<String, dynamic>),
  token: json['token'] as String,
  tokenType: json['token_type'] as String? ?? 'Bearer',
);

Map<String, dynamic> _$LoginDataToJson(_LoginData instance) =>
    <String, dynamic>{
      'user': instance.user,
      'token': instance.token,
      'token_type': instance.tokenType,
    };

_MolaUser _$MolaUserFromJson(Map<String, dynamic> json) => _MolaUser(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
  phone: json['phone'] as String?,
  role: json['role'] as String? ?? 'customer',
);

Map<String, dynamic> _$MolaUserToJson(_MolaUser instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'phone': instance.phone,
  'role': instance.role,
};

_MolaProfile _$MolaProfileFromJson(Map<String, dynamic> json) => _MolaProfile(
  fullName: json['full_name'] as String?,
  gender: json['gender'] as String?,
  birthDate: json['birth_date'] as String?,
  avatar: json['avatar'] as String?,
  address: json['address'] as String?,
  city: json['city'] as String?,
  province: json['province'] as String?,
  postalCode: json['postal_code'] as String?,
);

Map<String, dynamic> _$MolaProfileToJson(_MolaProfile instance) =>
    <String, dynamic>{
      'full_name': instance.fullName,
      'gender': instance.gender,
      'birth_date': instance.birthDate,
      'avatar': instance.avatar,
      'address': instance.address,
      'city': instance.city,
      'province': instance.province,
      'postal_code': instance.postalCode,
    };

_ProfileData _$ProfileDataFromJson(Map<String, dynamic> json) => _ProfileData(
  user: MolaUser.fromJson(json['user'] as Map<String, dynamic>),
  profile: json['profile'] == null
      ? null
      : MolaProfile.fromJson(json['profile'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ProfileDataToJson(_ProfileData instance) =>
    <String, dynamic>{'user': instance.user, 'profile': instance.profile};

_UpdateProfileRequest _$UpdateProfileRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateProfileRequest(
  name: json['name'] as String?,
  phone: json['phone'] as String?,
  fullName: json['full_name'] as String?,
  gender: json['gender'] as String?,
  birthDate: json['birth_date'] as String?,
  address: json['address'] as String?,
  city: json['city'] as String?,
  province: json['province'] as String?,
  postalCode: json['postal_code'] as String?,
);

Map<String, dynamic> _$UpdateProfileRequestToJson(
  _UpdateProfileRequest instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'phone': ?instance.phone,
  'full_name': ?instance.fullName,
  'gender': ?instance.gender,
  'birth_date': ?instance.birthDate,
  'address': ?instance.address,
  'city': ?instance.city,
  'province': ?instance.province,
  'postal_code': ?instance.postalCode,
};

_MolaCategory _$MolaCategoryFromJson(Map<String, dynamic> json) =>
    _MolaCategory(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      image: json['image'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      productsCount: (json['products_count'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$MolaCategoryToJson(_MolaCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'description': instance.description,
      'image': instance.image,
      'is_active': instance.isActive,
      'products_count': instance.productsCount,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

_MolaProduct _$MolaProductFromJson(Map<String, dynamic> json) => _MolaProduct(
  id: (json['id'] as num).toInt(),
  categoryId: _toInt(_readCategoryId(json, 'category_id')),
  name: json['name'] as String,
  slug: json['slug'] as String,
  sku: json['sku'] as String? ?? '',
  description: json['description'] as String? ?? '',
  price: _toInt(json['price']),
  stock: _toInt(json['stock']),
  weight: json['weight'] == null ? 0 : _toDouble(json['weight']),
  isActive: json['is_active'] as bool? ?? true,
  image: _readImageUrl(json, 'image') as String?,
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
  category: json['category'] == null
      ? null
      : MolaCategory.fromJson(json['category'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MolaProductToJson(_MolaProduct instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category_id': instance.categoryId,
      'name': instance.name,
      'slug': instance.slug,
      'sku': instance.sku,
      'description': instance.description,
      'price': instance.price,
      'stock': instance.stock,
      'weight': instance.weight,
      'is_active': instance.isActive,
      'image': instance.image,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'category': instance.category,
    };

_ProductListData _$ProductListDataFromJson(Map<String, dynamic> json) =>
    _ProductListData(
      products: (json['products'] as List<dynamic>)
          .map((e) => MolaProduct.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: Pagination.fromJson(
        json['pagination'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$ProductListDataToJson(_ProductListData instance) =>
    <String, dynamic>{
      'products': instance.products,
      'pagination': instance.pagination,
    };

_Pagination _$PaginationFromJson(Map<String, dynamic> json) => _Pagination(
  currentPage: (json['current_page'] as num).toInt(),
  perPage: (json['per_page'] as num).toInt(),
  total: (json['total'] as num).toInt(),
  lastPage: (json['last_page'] as num?)?.toInt(),
  nextPageUrl: json['next_page_url'] as String?,
  prevPageUrl: json['prev_page_url'] as String?,
  from: (json['from'] as num?)?.toInt(),
  to: (json['to'] as num?)?.toInt(),
);

Map<String, dynamic> _$PaginationToJson(_Pagination instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'per_page': instance.perPage,
      'total': instance.total,
      'last_page': instance.lastPage,
      'next_page_url': instance.nextPageUrl,
      'prev_page_url': instance.prevPageUrl,
      'from': instance.from,
      'to': instance.to,
    };

_CartItem _$CartItemFromJson(Map<String, dynamic> json) => _CartItem(
  id: (json['id'] as num).toInt(),
  productId: (json['product_id'] as num).toInt(),
  quantity: (json['quantity'] as num).toInt(),
  product: MolaProduct.fromJson(json['product'] as Map<String, dynamic>),
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$CartItemToJson(_CartItem instance) => <String, dynamic>{
  'id': instance.id,
  'product_id': instance.productId,
  'quantity': instance.quantity,
  'product': instance.product,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
};

_CartData _$CartDataFromJson(Map<String, dynamic> json) => _CartData(
  items: (json['items'] as List<dynamic>)
      .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  totalItems: (json['total_items'] as num).toInt(),
  totalPrice: (json['total_price'] as num).toInt(),
);

Map<String, dynamic> _$CartDataToJson(_CartData instance) => <String, dynamic>{
  'items': instance.items,
  'total_items': instance.totalItems,
  'total_price': instance.totalPrice,
};

_CartItemRequest _$CartItemRequestFromJson(Map<String, dynamic> json) =>
    _CartItemRequest(
      productId: (json['product_id'] as num).toInt(),
      quantity: (json['quantity'] as num).toInt(),
    );

Map<String, dynamic> _$CartItemRequestToJson(_CartItemRequest instance) =>
    <String, dynamic>{
      'product_id': instance.productId,
      'quantity': instance.quantity,
    };

_HistoryItem _$HistoryItemFromJson(Map<String, dynamic> json) => _HistoryItem(
  id: (json['id'] as num).toInt(),
  activity: json['activity'] as String,
  description: json['description'] as String?,
  metadata: json['metadata'] as Map<String, dynamic>?,
  ipAddress: json['ip_address'] as String?,
  userAgent: json['user_agent'] as String?,
  createdAt: json['created_at'] as String,
);

Map<String, dynamic> _$HistoryItemToJson(_HistoryItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'activity': instance.activity,
      'description': instance.description,
      'metadata': instance.metadata,
      'ip_address': instance.ipAddress,
      'user_agent': instance.userAgent,
      'created_at': instance.createdAt,
    };

_HistoryListData _$HistoryListDataFromJson(Map<String, dynamic> json) =>
    _HistoryListData(
      histories: (json['histories'] as List<dynamic>)
          .map((e) => HistoryItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: Pagination.fromJson(
        json['pagination'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$HistoryListDataToJson(_HistoryListData instance) =>
    <String, dynamic>{
      'histories': instance.histories,
      'pagination': instance.pagination,
    };

_NotificationItem _$NotificationItemFromJson(Map<String, dynamic> json) =>
    _NotificationItem(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      message: json['message'] as String,
      isRead: json['is_read'] as bool? ?? false,
      type: json['type'] as String?,
      data: json['data'] as Map<String, dynamic>?,
      createdAt: json['created_at'] as String,
    );

Map<String, dynamic> _$NotificationItemToJson(_NotificationItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'message': instance.message,
      'is_read': instance.isRead,
      'type': instance.type,
      'data': instance.data,
      'created_at': instance.createdAt,
    };

_NotificationListData _$NotificationListDataFromJson(
  Map<String, dynamic> json,
) => _NotificationListData(
  notifications: (json['notifications'] as List<dynamic>)
      .map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: Pagination.fromJson(json['pagination'] as Map<String, dynamic>),
);

Map<String, dynamic> _$NotificationListDataToJson(
  _NotificationListData instance,
) => <String, dynamic>{
  'notifications': instance.notifications,
  'pagination': instance.pagination,
};

_SuccessMessage _$SuccessMessageFromJson(Map<String, dynamic> json) =>
    _SuccessMessage(message: json['message'] as String);

Map<String, dynamic> _$SuccessMessageToJson(_SuccessMessage instance) =>
    <String, dynamic>{'message': instance.message};
