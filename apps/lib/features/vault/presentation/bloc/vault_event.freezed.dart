// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$VaultEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String accountId) loadAccountVaults,
    required TResult Function(List<VaultEntity> vaults) vaultsUpdated,
    required TResult Function(List<AccountEntity> accounts) accountsUpdated,
    required TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)
        created,
    required TResult Function(String vaultId, BigInt amount) fundsAllocated,
    required TResult Function(String vaultId, BigInt amount) fundsWithdrawn,
    required TResult Function(String vaultId) deleted,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String accountId)? loadAccountVaults,
    TResult? Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult? Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult? Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult? Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult? Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult? Function(String vaultId)? deleted,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String accountId)? loadAccountVaults,
    TResult Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult Function(String vaultId)? deleted,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(VaultLoadAccountVaults value) loadAccountVaults,
    required TResult Function(VaultsUpdated value) vaultsUpdated,
    required TResult Function(VaultAccountsUpdated value) accountsUpdated,
    required TResult Function(VaultCreated value) created,
    required TResult Function(VaultFundsAllocated value) fundsAllocated,
    required TResult Function(VaultFundsWithdrawn value) fundsWithdrawn,
    required TResult Function(VaultDeleted value) deleted,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult? Function(VaultsUpdated value)? vaultsUpdated,
    TResult? Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult? Function(VaultCreated value)? created,
    TResult? Function(VaultFundsAllocated value)? fundsAllocated,
    TResult? Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult? Function(VaultDeleted value)? deleted,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult Function(VaultsUpdated value)? vaultsUpdated,
    TResult Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult Function(VaultCreated value)? created,
    TResult Function(VaultFundsAllocated value)? fundsAllocated,
    TResult Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult Function(VaultDeleted value)? deleted,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $VaultEventCopyWith<$Res> {
  factory $VaultEventCopyWith(
          VaultEvent value, $Res Function(VaultEvent) then) =
      _$VaultEventCopyWithImpl<$Res, VaultEvent>;
}

/// @nodoc
class _$VaultEventCopyWithImpl<$Res, $Val extends VaultEvent>
    implements $VaultEventCopyWith<$Res> {
  _$VaultEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$VaultLoadAccountVaultsImplCopyWith<$Res> {
  factory _$$VaultLoadAccountVaultsImplCopyWith(
          _$VaultLoadAccountVaultsImpl value,
          $Res Function(_$VaultLoadAccountVaultsImpl) then) =
      __$$VaultLoadAccountVaultsImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String accountId});
}

/// @nodoc
class __$$VaultLoadAccountVaultsImplCopyWithImpl<$Res>
    extends _$VaultEventCopyWithImpl<$Res, _$VaultLoadAccountVaultsImpl>
    implements _$$VaultLoadAccountVaultsImplCopyWith<$Res> {
  __$$VaultLoadAccountVaultsImplCopyWithImpl(
      _$VaultLoadAccountVaultsImpl _value,
      $Res Function(_$VaultLoadAccountVaultsImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accountId = null,
  }) {
    return _then(_$VaultLoadAccountVaultsImpl(
      null == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$VaultLoadAccountVaultsImpl implements VaultLoadAccountVaults {
  const _$VaultLoadAccountVaultsImpl(this.accountId);

  @override
  final String accountId;

  @override
  String toString() {
    return 'VaultEvent.loadAccountVaults(accountId: $accountId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VaultLoadAccountVaultsImpl &&
            (identical(other.accountId, accountId) ||
                other.accountId == accountId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, accountId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$VaultLoadAccountVaultsImplCopyWith<_$VaultLoadAccountVaultsImpl>
      get copyWith => __$$VaultLoadAccountVaultsImplCopyWithImpl<
          _$VaultLoadAccountVaultsImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String accountId) loadAccountVaults,
    required TResult Function(List<VaultEntity> vaults) vaultsUpdated,
    required TResult Function(List<AccountEntity> accounts) accountsUpdated,
    required TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)
        created,
    required TResult Function(String vaultId, BigInt amount) fundsAllocated,
    required TResult Function(String vaultId, BigInt amount) fundsWithdrawn,
    required TResult Function(String vaultId) deleted,
  }) {
    return loadAccountVaults(accountId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String accountId)? loadAccountVaults,
    TResult? Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult? Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult? Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult? Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult? Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult? Function(String vaultId)? deleted,
  }) {
    return loadAccountVaults?.call(accountId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String accountId)? loadAccountVaults,
    TResult Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult Function(String vaultId)? deleted,
    required TResult orElse(),
  }) {
    if (loadAccountVaults != null) {
      return loadAccountVaults(accountId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(VaultLoadAccountVaults value) loadAccountVaults,
    required TResult Function(VaultsUpdated value) vaultsUpdated,
    required TResult Function(VaultAccountsUpdated value) accountsUpdated,
    required TResult Function(VaultCreated value) created,
    required TResult Function(VaultFundsAllocated value) fundsAllocated,
    required TResult Function(VaultFundsWithdrawn value) fundsWithdrawn,
    required TResult Function(VaultDeleted value) deleted,
  }) {
    return loadAccountVaults(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult? Function(VaultsUpdated value)? vaultsUpdated,
    TResult? Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult? Function(VaultCreated value)? created,
    TResult? Function(VaultFundsAllocated value)? fundsAllocated,
    TResult? Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult? Function(VaultDeleted value)? deleted,
  }) {
    return loadAccountVaults?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult Function(VaultsUpdated value)? vaultsUpdated,
    TResult Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult Function(VaultCreated value)? created,
    TResult Function(VaultFundsAllocated value)? fundsAllocated,
    TResult Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult Function(VaultDeleted value)? deleted,
    required TResult orElse(),
  }) {
    if (loadAccountVaults != null) {
      return loadAccountVaults(this);
    }
    return orElse();
  }
}

abstract class VaultLoadAccountVaults implements VaultEvent {
  const factory VaultLoadAccountVaults(final String accountId) =
      _$VaultLoadAccountVaultsImpl;

  String get accountId;
  @JsonKey(ignore: true)
  _$$VaultLoadAccountVaultsImplCopyWith<_$VaultLoadAccountVaultsImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$VaultsUpdatedImplCopyWith<$Res> {
  factory _$$VaultsUpdatedImplCopyWith(
          _$VaultsUpdatedImpl value, $Res Function(_$VaultsUpdatedImpl) then) =
      __$$VaultsUpdatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<VaultEntity> vaults});
}

/// @nodoc
class __$$VaultsUpdatedImplCopyWithImpl<$Res>
    extends _$VaultEventCopyWithImpl<$Res, _$VaultsUpdatedImpl>
    implements _$$VaultsUpdatedImplCopyWith<$Res> {
  __$$VaultsUpdatedImplCopyWithImpl(
      _$VaultsUpdatedImpl _value, $Res Function(_$VaultsUpdatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? vaults = null,
  }) {
    return _then(_$VaultsUpdatedImpl(
      null == vaults
          ? _value._vaults
          : vaults // ignore: cast_nullable_to_non_nullable
              as List<VaultEntity>,
    ));
  }
}

/// @nodoc

class _$VaultsUpdatedImpl implements VaultsUpdated {
  const _$VaultsUpdatedImpl(final List<VaultEntity> vaults) : _vaults = vaults;

  final List<VaultEntity> _vaults;
  @override
  List<VaultEntity> get vaults {
    if (_vaults is EqualUnmodifiableListView) return _vaults;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_vaults);
  }

  @override
  String toString() {
    return 'VaultEvent.vaultsUpdated(vaults: $vaults)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VaultsUpdatedImpl &&
            const DeepCollectionEquality().equals(other._vaults, _vaults));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_vaults));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$VaultsUpdatedImplCopyWith<_$VaultsUpdatedImpl> get copyWith =>
      __$$VaultsUpdatedImplCopyWithImpl<_$VaultsUpdatedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String accountId) loadAccountVaults,
    required TResult Function(List<VaultEntity> vaults) vaultsUpdated,
    required TResult Function(List<AccountEntity> accounts) accountsUpdated,
    required TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)
        created,
    required TResult Function(String vaultId, BigInt amount) fundsAllocated,
    required TResult Function(String vaultId, BigInt amount) fundsWithdrawn,
    required TResult Function(String vaultId) deleted,
  }) {
    return vaultsUpdated(vaults);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String accountId)? loadAccountVaults,
    TResult? Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult? Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult? Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult? Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult? Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult? Function(String vaultId)? deleted,
  }) {
    return vaultsUpdated?.call(vaults);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String accountId)? loadAccountVaults,
    TResult Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult Function(String vaultId)? deleted,
    required TResult orElse(),
  }) {
    if (vaultsUpdated != null) {
      return vaultsUpdated(vaults);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(VaultLoadAccountVaults value) loadAccountVaults,
    required TResult Function(VaultsUpdated value) vaultsUpdated,
    required TResult Function(VaultAccountsUpdated value) accountsUpdated,
    required TResult Function(VaultCreated value) created,
    required TResult Function(VaultFundsAllocated value) fundsAllocated,
    required TResult Function(VaultFundsWithdrawn value) fundsWithdrawn,
    required TResult Function(VaultDeleted value) deleted,
  }) {
    return vaultsUpdated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult? Function(VaultsUpdated value)? vaultsUpdated,
    TResult? Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult? Function(VaultCreated value)? created,
    TResult? Function(VaultFundsAllocated value)? fundsAllocated,
    TResult? Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult? Function(VaultDeleted value)? deleted,
  }) {
    return vaultsUpdated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult Function(VaultsUpdated value)? vaultsUpdated,
    TResult Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult Function(VaultCreated value)? created,
    TResult Function(VaultFundsAllocated value)? fundsAllocated,
    TResult Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult Function(VaultDeleted value)? deleted,
    required TResult orElse(),
  }) {
    if (vaultsUpdated != null) {
      return vaultsUpdated(this);
    }
    return orElse();
  }
}

abstract class VaultsUpdated implements VaultEvent {
  const factory VaultsUpdated(final List<VaultEntity> vaults) =
      _$VaultsUpdatedImpl;

  List<VaultEntity> get vaults;
  @JsonKey(ignore: true)
  _$$VaultsUpdatedImplCopyWith<_$VaultsUpdatedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$VaultAccountsUpdatedImplCopyWith<$Res> {
  factory _$$VaultAccountsUpdatedImplCopyWith(_$VaultAccountsUpdatedImpl value,
          $Res Function(_$VaultAccountsUpdatedImpl) then) =
      __$$VaultAccountsUpdatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<AccountEntity> accounts});
}

/// @nodoc
class __$$VaultAccountsUpdatedImplCopyWithImpl<$Res>
    extends _$VaultEventCopyWithImpl<$Res, _$VaultAccountsUpdatedImpl>
    implements _$$VaultAccountsUpdatedImplCopyWith<$Res> {
  __$$VaultAccountsUpdatedImplCopyWithImpl(_$VaultAccountsUpdatedImpl _value,
      $Res Function(_$VaultAccountsUpdatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accounts = null,
  }) {
    return _then(_$VaultAccountsUpdatedImpl(
      null == accounts
          ? _value._accounts
          : accounts // ignore: cast_nullable_to_non_nullable
              as List<AccountEntity>,
    ));
  }
}

/// @nodoc

class _$VaultAccountsUpdatedImpl implements VaultAccountsUpdated {
  const _$VaultAccountsUpdatedImpl(final List<AccountEntity> accounts)
      : _accounts = accounts;

  final List<AccountEntity> _accounts;
  @override
  List<AccountEntity> get accounts {
    if (_accounts is EqualUnmodifiableListView) return _accounts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_accounts);
  }

  @override
  String toString() {
    return 'VaultEvent.accountsUpdated(accounts: $accounts)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VaultAccountsUpdatedImpl &&
            const DeepCollectionEquality().equals(other._accounts, _accounts));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_accounts));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$VaultAccountsUpdatedImplCopyWith<_$VaultAccountsUpdatedImpl>
      get copyWith =>
          __$$VaultAccountsUpdatedImplCopyWithImpl<_$VaultAccountsUpdatedImpl>(
              this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String accountId) loadAccountVaults,
    required TResult Function(List<VaultEntity> vaults) vaultsUpdated,
    required TResult Function(List<AccountEntity> accounts) accountsUpdated,
    required TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)
        created,
    required TResult Function(String vaultId, BigInt amount) fundsAllocated,
    required TResult Function(String vaultId, BigInt amount) fundsWithdrawn,
    required TResult Function(String vaultId) deleted,
  }) {
    return accountsUpdated(accounts);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String accountId)? loadAccountVaults,
    TResult? Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult? Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult? Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult? Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult? Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult? Function(String vaultId)? deleted,
  }) {
    return accountsUpdated?.call(accounts);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String accountId)? loadAccountVaults,
    TResult Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult Function(String vaultId)? deleted,
    required TResult orElse(),
  }) {
    if (accountsUpdated != null) {
      return accountsUpdated(accounts);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(VaultLoadAccountVaults value) loadAccountVaults,
    required TResult Function(VaultsUpdated value) vaultsUpdated,
    required TResult Function(VaultAccountsUpdated value) accountsUpdated,
    required TResult Function(VaultCreated value) created,
    required TResult Function(VaultFundsAllocated value) fundsAllocated,
    required TResult Function(VaultFundsWithdrawn value) fundsWithdrawn,
    required TResult Function(VaultDeleted value) deleted,
  }) {
    return accountsUpdated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult? Function(VaultsUpdated value)? vaultsUpdated,
    TResult? Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult? Function(VaultCreated value)? created,
    TResult? Function(VaultFundsAllocated value)? fundsAllocated,
    TResult? Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult? Function(VaultDeleted value)? deleted,
  }) {
    return accountsUpdated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult Function(VaultsUpdated value)? vaultsUpdated,
    TResult Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult Function(VaultCreated value)? created,
    TResult Function(VaultFundsAllocated value)? fundsAllocated,
    TResult Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult Function(VaultDeleted value)? deleted,
    required TResult orElse(),
  }) {
    if (accountsUpdated != null) {
      return accountsUpdated(this);
    }
    return orElse();
  }
}

abstract class VaultAccountsUpdated implements VaultEvent {
  const factory VaultAccountsUpdated(final List<AccountEntity> accounts) =
      _$VaultAccountsUpdatedImpl;

  List<AccountEntity> get accounts;
  @JsonKey(ignore: true)
  _$$VaultAccountsUpdatedImplCopyWith<_$VaultAccountsUpdatedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$VaultCreatedImplCopyWith<$Res> {
  factory _$$VaultCreatedImplCopyWith(
          _$VaultCreatedImpl value, $Res Function(_$VaultCreatedImpl) then) =
      __$$VaultCreatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String accountId,
      String name,
      BigInt? targetAmount,
      BigInt? initialBalance,
      DateTime? targetDate,
      String icon,
      String colorHex,
      bool isLocked});
}

/// @nodoc
class __$$VaultCreatedImplCopyWithImpl<$Res>
    extends _$VaultEventCopyWithImpl<$Res, _$VaultCreatedImpl>
    implements _$$VaultCreatedImplCopyWith<$Res> {
  __$$VaultCreatedImplCopyWithImpl(
      _$VaultCreatedImpl _value, $Res Function(_$VaultCreatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accountId = null,
    Object? name = null,
    Object? targetAmount = freezed,
    Object? initialBalance = freezed,
    Object? targetDate = freezed,
    Object? icon = null,
    Object? colorHex = null,
    Object? isLocked = null,
  }) {
    return _then(_$VaultCreatedImpl(
      accountId: null == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      targetAmount: freezed == targetAmount
          ? _value.targetAmount
          : targetAmount // ignore: cast_nullable_to_non_nullable
              as BigInt?,
      initialBalance: freezed == initialBalance
          ? _value.initialBalance
          : initialBalance // ignore: cast_nullable_to_non_nullable
              as BigInt?,
      targetDate: freezed == targetDate
          ? _value.targetDate
          : targetDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
      colorHex: null == colorHex
          ? _value.colorHex
          : colorHex // ignore: cast_nullable_to_non_nullable
              as String,
      isLocked: null == isLocked
          ? _value.isLocked
          : isLocked // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$VaultCreatedImpl implements VaultCreated {
  const _$VaultCreatedImpl(
      {required this.accountId,
      required this.name,
      this.targetAmount,
      this.initialBalance,
      this.targetDate,
      this.icon = 'vault',
      this.colorHex = '#8DB355',
      this.isLocked = false});

  @override
  final String accountId;
  @override
  final String name;
  @override
  final BigInt? targetAmount;
  @override
  final BigInt? initialBalance;
  @override
  final DateTime? targetDate;
  @override
  @JsonKey()
  final String icon;
  @override
  @JsonKey()
  final String colorHex;
  @override
  @JsonKey()
  final bool isLocked;

  @override
  String toString() {
    return 'VaultEvent.created(accountId: $accountId, name: $name, targetAmount: $targetAmount, initialBalance: $initialBalance, targetDate: $targetDate, icon: $icon, colorHex: $colorHex, isLocked: $isLocked)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VaultCreatedImpl &&
            (identical(other.accountId, accountId) ||
                other.accountId == accountId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.targetAmount, targetAmount) ||
                other.targetAmount == targetAmount) &&
            (identical(other.initialBalance, initialBalance) ||
                other.initialBalance == initialBalance) &&
            (identical(other.targetDate, targetDate) ||
                other.targetDate == targetDate) &&
            (identical(other.icon, icon) || other.icon == icon) &&
            (identical(other.colorHex, colorHex) ||
                other.colorHex == colorHex) &&
            (identical(other.isLocked, isLocked) ||
                other.isLocked == isLocked));
  }

  @override
  int get hashCode => Object.hash(runtimeType, accountId, name, targetAmount,
      initialBalance, targetDate, icon, colorHex, isLocked);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$VaultCreatedImplCopyWith<_$VaultCreatedImpl> get copyWith =>
      __$$VaultCreatedImplCopyWithImpl<_$VaultCreatedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String accountId) loadAccountVaults,
    required TResult Function(List<VaultEntity> vaults) vaultsUpdated,
    required TResult Function(List<AccountEntity> accounts) accountsUpdated,
    required TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)
        created,
    required TResult Function(String vaultId, BigInt amount) fundsAllocated,
    required TResult Function(String vaultId, BigInt amount) fundsWithdrawn,
    required TResult Function(String vaultId) deleted,
  }) {
    return created(accountId, name, targetAmount, initialBalance, targetDate,
        icon, colorHex, isLocked);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String accountId)? loadAccountVaults,
    TResult? Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult? Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult? Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult? Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult? Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult? Function(String vaultId)? deleted,
  }) {
    return created?.call(accountId, name, targetAmount, initialBalance,
        targetDate, icon, colorHex, isLocked);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String accountId)? loadAccountVaults,
    TResult Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult Function(String vaultId)? deleted,
    required TResult orElse(),
  }) {
    if (created != null) {
      return created(accountId, name, targetAmount, initialBalance, targetDate,
          icon, colorHex, isLocked);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(VaultLoadAccountVaults value) loadAccountVaults,
    required TResult Function(VaultsUpdated value) vaultsUpdated,
    required TResult Function(VaultAccountsUpdated value) accountsUpdated,
    required TResult Function(VaultCreated value) created,
    required TResult Function(VaultFundsAllocated value) fundsAllocated,
    required TResult Function(VaultFundsWithdrawn value) fundsWithdrawn,
    required TResult Function(VaultDeleted value) deleted,
  }) {
    return created(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult? Function(VaultsUpdated value)? vaultsUpdated,
    TResult? Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult? Function(VaultCreated value)? created,
    TResult? Function(VaultFundsAllocated value)? fundsAllocated,
    TResult? Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult? Function(VaultDeleted value)? deleted,
  }) {
    return created?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult Function(VaultsUpdated value)? vaultsUpdated,
    TResult Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult Function(VaultCreated value)? created,
    TResult Function(VaultFundsAllocated value)? fundsAllocated,
    TResult Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult Function(VaultDeleted value)? deleted,
    required TResult orElse(),
  }) {
    if (created != null) {
      return created(this);
    }
    return orElse();
  }
}

abstract class VaultCreated implements VaultEvent {
  const factory VaultCreated(
      {required final String accountId,
      required final String name,
      final BigInt? targetAmount,
      final BigInt? initialBalance,
      final DateTime? targetDate,
      final String icon,
      final String colorHex,
      final bool isLocked}) = _$VaultCreatedImpl;

  String get accountId;
  String get name;
  BigInt? get targetAmount;
  BigInt? get initialBalance;
  DateTime? get targetDate;
  String get icon;
  String get colorHex;
  bool get isLocked;
  @JsonKey(ignore: true)
  _$$VaultCreatedImplCopyWith<_$VaultCreatedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$VaultFundsAllocatedImplCopyWith<$Res> {
  factory _$$VaultFundsAllocatedImplCopyWith(_$VaultFundsAllocatedImpl value,
          $Res Function(_$VaultFundsAllocatedImpl) then) =
      __$$VaultFundsAllocatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String vaultId, BigInt amount});
}

/// @nodoc
class __$$VaultFundsAllocatedImplCopyWithImpl<$Res>
    extends _$VaultEventCopyWithImpl<$Res, _$VaultFundsAllocatedImpl>
    implements _$$VaultFundsAllocatedImplCopyWith<$Res> {
  __$$VaultFundsAllocatedImplCopyWithImpl(_$VaultFundsAllocatedImpl _value,
      $Res Function(_$VaultFundsAllocatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? vaultId = null,
    Object? amount = null,
  }) {
    return _then(_$VaultFundsAllocatedImpl(
      vaultId: null == vaultId
          ? _value.vaultId
          : vaultId // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as BigInt,
    ));
  }
}

/// @nodoc

class _$VaultFundsAllocatedImpl implements VaultFundsAllocated {
  const _$VaultFundsAllocatedImpl(
      {required this.vaultId, required this.amount});

  @override
  final String vaultId;
  @override
  final BigInt amount;

  @override
  String toString() {
    return 'VaultEvent.fundsAllocated(vaultId: $vaultId, amount: $amount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VaultFundsAllocatedImpl &&
            (identical(other.vaultId, vaultId) || other.vaultId == vaultId) &&
            (identical(other.amount, amount) || other.amount == amount));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vaultId, amount);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$VaultFundsAllocatedImplCopyWith<_$VaultFundsAllocatedImpl> get copyWith =>
      __$$VaultFundsAllocatedImplCopyWithImpl<_$VaultFundsAllocatedImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String accountId) loadAccountVaults,
    required TResult Function(List<VaultEntity> vaults) vaultsUpdated,
    required TResult Function(List<AccountEntity> accounts) accountsUpdated,
    required TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)
        created,
    required TResult Function(String vaultId, BigInt amount) fundsAllocated,
    required TResult Function(String vaultId, BigInt amount) fundsWithdrawn,
    required TResult Function(String vaultId) deleted,
  }) {
    return fundsAllocated(vaultId, amount);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String accountId)? loadAccountVaults,
    TResult? Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult? Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult? Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult? Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult? Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult? Function(String vaultId)? deleted,
  }) {
    return fundsAllocated?.call(vaultId, amount);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String accountId)? loadAccountVaults,
    TResult Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult Function(String vaultId)? deleted,
    required TResult orElse(),
  }) {
    if (fundsAllocated != null) {
      return fundsAllocated(vaultId, amount);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(VaultLoadAccountVaults value) loadAccountVaults,
    required TResult Function(VaultsUpdated value) vaultsUpdated,
    required TResult Function(VaultAccountsUpdated value) accountsUpdated,
    required TResult Function(VaultCreated value) created,
    required TResult Function(VaultFundsAllocated value) fundsAllocated,
    required TResult Function(VaultFundsWithdrawn value) fundsWithdrawn,
    required TResult Function(VaultDeleted value) deleted,
  }) {
    return fundsAllocated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult? Function(VaultsUpdated value)? vaultsUpdated,
    TResult? Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult? Function(VaultCreated value)? created,
    TResult? Function(VaultFundsAllocated value)? fundsAllocated,
    TResult? Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult? Function(VaultDeleted value)? deleted,
  }) {
    return fundsAllocated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult Function(VaultsUpdated value)? vaultsUpdated,
    TResult Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult Function(VaultCreated value)? created,
    TResult Function(VaultFundsAllocated value)? fundsAllocated,
    TResult Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult Function(VaultDeleted value)? deleted,
    required TResult orElse(),
  }) {
    if (fundsAllocated != null) {
      return fundsAllocated(this);
    }
    return orElse();
  }
}

abstract class VaultFundsAllocated implements VaultEvent {
  const factory VaultFundsAllocated(
      {required final String vaultId,
      required final BigInt amount}) = _$VaultFundsAllocatedImpl;

  String get vaultId;
  BigInt get amount;
  @JsonKey(ignore: true)
  _$$VaultFundsAllocatedImplCopyWith<_$VaultFundsAllocatedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$VaultFundsWithdrawnImplCopyWith<$Res> {
  factory _$$VaultFundsWithdrawnImplCopyWith(_$VaultFundsWithdrawnImpl value,
          $Res Function(_$VaultFundsWithdrawnImpl) then) =
      __$$VaultFundsWithdrawnImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String vaultId, BigInt amount});
}

/// @nodoc
class __$$VaultFundsWithdrawnImplCopyWithImpl<$Res>
    extends _$VaultEventCopyWithImpl<$Res, _$VaultFundsWithdrawnImpl>
    implements _$$VaultFundsWithdrawnImplCopyWith<$Res> {
  __$$VaultFundsWithdrawnImplCopyWithImpl(_$VaultFundsWithdrawnImpl _value,
      $Res Function(_$VaultFundsWithdrawnImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? vaultId = null,
    Object? amount = null,
  }) {
    return _then(_$VaultFundsWithdrawnImpl(
      vaultId: null == vaultId
          ? _value.vaultId
          : vaultId // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as BigInt,
    ));
  }
}

/// @nodoc

class _$VaultFundsWithdrawnImpl implements VaultFundsWithdrawn {
  const _$VaultFundsWithdrawnImpl(
      {required this.vaultId, required this.amount});

  @override
  final String vaultId;
  @override
  final BigInt amount;

  @override
  String toString() {
    return 'VaultEvent.fundsWithdrawn(vaultId: $vaultId, amount: $amount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VaultFundsWithdrawnImpl &&
            (identical(other.vaultId, vaultId) || other.vaultId == vaultId) &&
            (identical(other.amount, amount) || other.amount == amount));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vaultId, amount);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$VaultFundsWithdrawnImplCopyWith<_$VaultFundsWithdrawnImpl> get copyWith =>
      __$$VaultFundsWithdrawnImplCopyWithImpl<_$VaultFundsWithdrawnImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String accountId) loadAccountVaults,
    required TResult Function(List<VaultEntity> vaults) vaultsUpdated,
    required TResult Function(List<AccountEntity> accounts) accountsUpdated,
    required TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)
        created,
    required TResult Function(String vaultId, BigInt amount) fundsAllocated,
    required TResult Function(String vaultId, BigInt amount) fundsWithdrawn,
    required TResult Function(String vaultId) deleted,
  }) {
    return fundsWithdrawn(vaultId, amount);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String accountId)? loadAccountVaults,
    TResult? Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult? Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult? Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult? Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult? Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult? Function(String vaultId)? deleted,
  }) {
    return fundsWithdrawn?.call(vaultId, amount);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String accountId)? loadAccountVaults,
    TResult Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult Function(String vaultId)? deleted,
    required TResult orElse(),
  }) {
    if (fundsWithdrawn != null) {
      return fundsWithdrawn(vaultId, amount);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(VaultLoadAccountVaults value) loadAccountVaults,
    required TResult Function(VaultsUpdated value) vaultsUpdated,
    required TResult Function(VaultAccountsUpdated value) accountsUpdated,
    required TResult Function(VaultCreated value) created,
    required TResult Function(VaultFundsAllocated value) fundsAllocated,
    required TResult Function(VaultFundsWithdrawn value) fundsWithdrawn,
    required TResult Function(VaultDeleted value) deleted,
  }) {
    return fundsWithdrawn(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult? Function(VaultsUpdated value)? vaultsUpdated,
    TResult? Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult? Function(VaultCreated value)? created,
    TResult? Function(VaultFundsAllocated value)? fundsAllocated,
    TResult? Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult? Function(VaultDeleted value)? deleted,
  }) {
    return fundsWithdrawn?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult Function(VaultsUpdated value)? vaultsUpdated,
    TResult Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult Function(VaultCreated value)? created,
    TResult Function(VaultFundsAllocated value)? fundsAllocated,
    TResult Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult Function(VaultDeleted value)? deleted,
    required TResult orElse(),
  }) {
    if (fundsWithdrawn != null) {
      return fundsWithdrawn(this);
    }
    return orElse();
  }
}

abstract class VaultFundsWithdrawn implements VaultEvent {
  const factory VaultFundsWithdrawn(
      {required final String vaultId,
      required final BigInt amount}) = _$VaultFundsWithdrawnImpl;

  String get vaultId;
  BigInt get amount;
  @JsonKey(ignore: true)
  _$$VaultFundsWithdrawnImplCopyWith<_$VaultFundsWithdrawnImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$VaultDeletedImplCopyWith<$Res> {
  factory _$$VaultDeletedImplCopyWith(
          _$VaultDeletedImpl value, $Res Function(_$VaultDeletedImpl) then) =
      __$$VaultDeletedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String vaultId});
}

/// @nodoc
class __$$VaultDeletedImplCopyWithImpl<$Res>
    extends _$VaultEventCopyWithImpl<$Res, _$VaultDeletedImpl>
    implements _$$VaultDeletedImplCopyWith<$Res> {
  __$$VaultDeletedImplCopyWithImpl(
      _$VaultDeletedImpl _value, $Res Function(_$VaultDeletedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? vaultId = null,
  }) {
    return _then(_$VaultDeletedImpl(
      null == vaultId
          ? _value.vaultId
          : vaultId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$VaultDeletedImpl implements VaultDeleted {
  const _$VaultDeletedImpl(this.vaultId);

  @override
  final String vaultId;

  @override
  String toString() {
    return 'VaultEvent.deleted(vaultId: $vaultId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VaultDeletedImpl &&
            (identical(other.vaultId, vaultId) || other.vaultId == vaultId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, vaultId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$VaultDeletedImplCopyWith<_$VaultDeletedImpl> get copyWith =>
      __$$VaultDeletedImplCopyWithImpl<_$VaultDeletedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String accountId) loadAccountVaults,
    required TResult Function(List<VaultEntity> vaults) vaultsUpdated,
    required TResult Function(List<AccountEntity> accounts) accountsUpdated,
    required TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)
        created,
    required TResult Function(String vaultId, BigInt amount) fundsAllocated,
    required TResult Function(String vaultId, BigInt amount) fundsWithdrawn,
    required TResult Function(String vaultId) deleted,
  }) {
    return deleted(vaultId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String accountId)? loadAccountVaults,
    TResult? Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult? Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult? Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult? Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult? Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult? Function(String vaultId)? deleted,
  }) {
    return deleted?.call(vaultId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String accountId)? loadAccountVaults,
    TResult Function(List<VaultEntity> vaults)? vaultsUpdated,
    TResult Function(List<AccountEntity> accounts)? accountsUpdated,
    TResult Function(
            String accountId,
            String name,
            BigInt? targetAmount,
            BigInt? initialBalance,
            DateTime? targetDate,
            String icon,
            String colorHex,
            bool isLocked)?
        created,
    TResult Function(String vaultId, BigInt amount)? fundsAllocated,
    TResult Function(String vaultId, BigInt amount)? fundsWithdrawn,
    TResult Function(String vaultId)? deleted,
    required TResult orElse(),
  }) {
    if (deleted != null) {
      return deleted(vaultId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(VaultLoadAccountVaults value) loadAccountVaults,
    required TResult Function(VaultsUpdated value) vaultsUpdated,
    required TResult Function(VaultAccountsUpdated value) accountsUpdated,
    required TResult Function(VaultCreated value) created,
    required TResult Function(VaultFundsAllocated value) fundsAllocated,
    required TResult Function(VaultFundsWithdrawn value) fundsWithdrawn,
    required TResult Function(VaultDeleted value) deleted,
  }) {
    return deleted(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult? Function(VaultsUpdated value)? vaultsUpdated,
    TResult? Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult? Function(VaultCreated value)? created,
    TResult? Function(VaultFundsAllocated value)? fundsAllocated,
    TResult? Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult? Function(VaultDeleted value)? deleted,
  }) {
    return deleted?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultLoadAccountVaults value)? loadAccountVaults,
    TResult Function(VaultsUpdated value)? vaultsUpdated,
    TResult Function(VaultAccountsUpdated value)? accountsUpdated,
    TResult Function(VaultCreated value)? created,
    TResult Function(VaultFundsAllocated value)? fundsAllocated,
    TResult Function(VaultFundsWithdrawn value)? fundsWithdrawn,
    TResult Function(VaultDeleted value)? deleted,
    required TResult orElse(),
  }) {
    if (deleted != null) {
      return deleted(this);
    }
    return orElse();
  }
}

abstract class VaultDeleted implements VaultEvent {
  const factory VaultDeleted(final String vaultId) = _$VaultDeletedImpl;

  String get vaultId;
  @JsonKey(ignore: true)
  _$$VaultDeletedImplCopyWith<_$VaultDeletedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
