#!/usr/bin/env bash
set -euo pipefail

# Build Together's Android SQLCipher library from publisher-signed source.
# No source or binary is downloaded by this script.

INPUTS_DIR=${TOGETHER_SQLCIPHER_INPUTS_DIR:?Set TOGETHER_SQLCIPHER_INPUTS_DIR to a directory containing the verified source inputs}
NDK_ROOT=${ANDROID_NDK_ROOT:?Set ANDROID_NDK_ROOT to Android NDK 28.2.13676358}
OUTPUT_DIR=${1:?Usage: build_sqlcipher_android.sh OUTPUT_DIR}
SOURCE_DATE_EPOCH=1796368822
export SOURCE_DATE_EPOCH

readonly SQLCIPHER_ARCHIVE_NAME=sqlcipher-4.21.0.zip
readonly OPENSSL_ARCHIVE_NAME=openssl-4.1.1.tar.gz
readonly SQLCIPHER_SHA256=2e483018f1f738969d61b123a6451c4abcf09e96f86ddcf17778a73e2a03ce0c
readonly OPENSSL_SHA256=cb6a1080edd2f71fd0cf785d57df479fe67998aa166151f407cb50e50db8fc62
readonly ZETETIC_PRIMARY_FINGERPRINT=D83F5F9EB811D6E6B4A0D9C5D1FA3A2A97ED25C2
readonly ZETETIC_SIGNING_FINGERPRINT=A4EA79E649E745B92117A56F0CB99EE267FD0322
readonly OPENSSL_PRIMARY_FINGERPRINT=B146647E45A7B33947AB226B2A2C87D161692D40
readonly OPENSSL_SIGNING_FINGERPRINT=C46ED3F2CBEFDA1FDAADA44264ED7B1DCCE71CB2
readonly JOBS=${TOGETHER_NATIVE_BUILD_JOBS:-8}
readonly SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
readonly REPO_ROOT=$(cd -- "$SCRIPT_DIR/../.." && pwd -P)
readonly MOBILE_BUILD_ROOT=$(realpath -m "$REPO_ROOT/apps/mobile/build")
readonly OUTPUT_ABS=$(realpath -m "$OUTPUT_DIR")

case "$OUTPUT_ABS" in
  "$MOBILE_BUILD_ROOT"/*) ;;
  *)
    printf 'Refusing to write generated native outputs outside apps/mobile/build.\n' >&2
    exit 2
    ;;
esac
OUTPUT_DIR=$OUTPUT_ABS

for tool in gpg sha256sum tar unzip make awk grep sed cp rm mkdir mktemp realpath; do
  command -v "$tool" >/dev/null || {
    printf 'Missing required local build tool: %s\n' "$tool" >&2
    exit 2
  }
done

if [[ ! "$JOBS" =~ ^[1-9][0-9]*$ ]]; then
  printf 'TOGETHER_NATIVE_BUILD_JOBS must be a positive integer.\n' >&2
  exit 2
fi

readonly NDK_REVISION=$(sed -n 's/^Pkg.Revision = //p' "$NDK_ROOT/source.properties")
if [[ "$NDK_REVISION" != 28.2.13676358 ]]; then
  printf 'Expected NDK 28.2.13676358, found %s.\n' "${NDK_REVISION:-unknown}" >&2
  exit 2
fi

readonly TOOLCHAIN="$NDK_ROOT/toolchains/llvm/prebuilt/linux-x86_64/bin"
readonly CLANG="$TOOLCHAIN/clang"
readonly READ_ELF="$TOOLCHAIN/llvm-readelf"
for tool in "$CLANG" "$READ_ELF" "$TOOLCHAIN/llvm-ar" "$TOOLCHAIN/llvm-ranlib"; do
  [[ -x "$tool" ]] || {
    printf 'Required NDK tool is missing: %s\n' "$(basename "$tool")" >&2
    exit 2
  }
done

readonly SQLCIPHER_ARCHIVE="$INPUTS_DIR/$SQLCIPHER_ARCHIVE_NAME"
readonly SQLCIPHER_SIGNATURE="$INPUTS_DIR/$SQLCIPHER_ARCHIVE_NAME.sig"
readonly ZETETIC_KEY="$INPUTS_DIR/zetetic-public-key.gpg"
readonly OPENSSL_ARCHIVE="$INPUTS_DIR/$OPENSSL_ARCHIVE_NAME"
readonly OPENSSL_SIGNATURE="$INPUTS_DIR/$OPENSSL_ARCHIVE_NAME.asc"
readonly OPENSSL_KEY="$INPUTS_DIR/openssl-key.asc"
for file in "$SQLCIPHER_ARCHIVE" "$SQLCIPHER_SIGNATURE" "$ZETETIC_KEY" \
  "$OPENSSL_ARCHIVE" "$OPENSSL_SIGNATURE" "$OPENSSL_KEY"; do
  [[ -f "$file" ]] || {
    printf 'Required signed build input is missing: %s\n' "$(basename "$file")" >&2
    exit 2
  }
done

verify_sha256() {
  local file=$1 expected=$2 actual
  actual=$(sha256sum "$file" | awk '{print $1}')
  [[ "$actual" == "$expected" ]] || {
    printf 'SHA-256 mismatch for %s: expected %s, got %s.\n' \
      "$(basename "$file")" "$expected" "$actual" >&2
    exit 3
  }
}

verify_sha256 "$SQLCIPHER_ARCHIVE" "$SQLCIPHER_SHA256"
verify_sha256 "$OPENSSL_ARCHIVE" "$OPENSSL_SHA256"

readonly OUTPUT_PARENT=$(dirname "$OUTPUT_DIR")
mkdir -p "$OUTPUT_PARENT"
readonly WORK_DIR=$(mktemp -d "$OUTPUT_PARENT/.sqlcipher-build.XXXXXXXX")
readonly GNUPGHOME="$WORK_DIR/gnupg"
mkdir -m 700 "$GNUPGHOME"
cleanup() { rm -rf "$WORK_DIR"; }
trap cleanup EXIT

verify_signed_archive() {
  local archive=$1 signature=$2 key=$3 expected_primary=$4 expected_signer=$5
  local status_file="$WORK_DIR/$(basename "$archive").status"
  local key_listing primary actual_signer actual_primary

  gpg --batch --homedir "$GNUPGHOME" --import "$key" >/dev/null 2>&1
  key_listing=$(gpg --batch --homedir "$GNUPGHOME" --with-colons \
    --fingerprint --list-keys "$expected_primary")
  primary=$(printf '%s\n' "$key_listing" | awk -F: '$1 == "fpr" { print $10; exit }')
  [[ "$primary" == "$expected_primary" ]] || {
    printf 'Publisher primary fingerprint mismatch for %s.\n' \
      "$(basename "$archive")" >&2
    exit 3
  }

  if ! gpg --batch --homedir "$GNUPGHOME" --status-fd 3 \
    --verify "$signature" "$archive" 3>"$status_file" >/dev/null 2>&1; then
    printf 'Detached signature verification failed for %s.\n' \
      "$(basename "$archive")" >&2
    exit 3
  fi
  read -r actual_signer actual_primary < <(
    awk '$2 == "VALIDSIG" { signer=$3; primary=$NF } END { print signer, primary }' \
      "$status_file"
  )
  [[ "$actual_signer" == "$expected_signer" && \
     "$actual_primary" == "$expected_primary" ]] || {
    printf 'Unexpected signature identity for %s.\n' \
      "$(basename "$archive")" >&2
    exit 3
  }
}

verify_signed_archive "$SQLCIPHER_ARCHIVE" "$SQLCIPHER_SIGNATURE" \
  "$ZETETIC_KEY" "$ZETETIC_PRIMARY_FINGERPRINT" "$ZETETIC_SIGNING_FINGERPRINT"
verify_signed_archive "$OPENSSL_ARCHIVE" "$OPENSSL_SIGNATURE" \
  "$OPENSSL_KEY" "$OPENSSL_PRIMARY_FINGERPRINT" "$OPENSSL_SIGNING_FINGERPRINT"

export ANDROID_NDK_ROOT="$NDK_ROOT"
export PATH="$TOOLCHAIN:$PATH"
readonly CLANG_VERSION=$($CLANG --version | sed -n '1p')
readonly ARM_CC="$TOOLCHAIN/aarch64-linux-android24-clang"
readonly X64_CC="$TOOLCHAIN/x86_64-linux-android24-clang"
[[ -x "$ARM_CC" && -x "$X64_CC" ]] || {
  printf 'NDK API 24 compiler wrappers are missing.\n' >&2
  exit 2
}

verify_native_library() {
  local library=$1 alignments dependencies dependency
  alignments=$($READ_ELF -lW "$library" | awk '$1 == "LOAD" { print tolower($NF) }')
  [[ -n "$alignments" ]] || {
    printf 'No ELF PT_LOAD segments found in %s.\n' "$(basename "$library")" >&2
    exit 4
  }
  while IFS= read -r alignment; do
    [[ "$alignment" == 0x4000 ]] || {
      printf 'PT_LOAD alignment is %s in %s, expected 0x4000.\n' \
        "$alignment" "$(basename "$library")" >&2
      exit 4
    }
  done <<< "$alignments"

  dependencies=$($READ_ELF -d "$library" | \
    sed -n 's/.*Shared library: \[\([^]]*\)\].*/\1/p')
  [[ -n "$dependencies" ]] || {
    printf 'Could not inspect dynamic dependencies in %s.\n' \
      "$(basename "$library")" >&2
    exit 4
  }
  while IFS= read -r dependency; do
    case "$dependency" in
      libc.so|libdl.so|liblog.so|libm.so|libz.so) ;;
      *)
        printf 'Unexpected native dependency %s in %s.\n' \
          "$dependency" "$(basename "$library")" >&2
        exit 4
        ;;
    esac
  done <<< "$dependencies"
  if $READ_ELF -d "$library" | grep -Eq 'RPATH|RUNPATH|libcrypto\.so|libssl\.so|libsqlite3\.so'; then
    printf 'Unexpected runtime path or dynamic SQLite/OpenSSL dependency in %s.\n' \
      "$(basename "$library")" >&2
    exit 4
  fi
}

manifest_has() {
  grep -Fqx "$1=$2" "$OUTPUT_DIR/BUILD-MANIFEST.txt"
}

existing_output_is_valid() {
  [[ -f "$OUTPUT_DIR/BUILD-MANIFEST.txt" && \
     -f "$OUTPUT_DIR/assets/third_party_licenses/SQLCipher-LICENSE.txt" && \
     -f "$OUTPUT_DIR/assets/third_party_licenses/OpenSSL-LICENSE.txt" ]] || return 1
  manifest_has format Together-SQLCipher-Android-Build-v1 || return 1
  manifest_has sqlcipher_version 4.21.0 || return 1
  manifest_has sqlcipher_source_sha256 "$SQLCIPHER_SHA256" || return 1
  manifest_has sqlcipher_primary_fingerprint "$ZETETIC_PRIMARY_FINGERPRINT" || return 1
  manifest_has sqlcipher_signing_fingerprint "$ZETETIC_SIGNING_FINGERPRINT" || return 1
  manifest_has sqlcipher_signature valid || return 1
  manifest_has openssl_version 4.1.1 || return 1
  manifest_has openssl_source_sha256 "$OPENSSL_SHA256" || return 1
  manifest_has openssl_primary_fingerprint "$OPENSSL_PRIMARY_FINGERPRINT" || return 1
  manifest_has openssl_signing_fingerprint "$OPENSSL_SIGNING_FINGERPRINT" || return 1
  manifest_has openssl_signature valid || return 1
  manifest_has ndk_revision "$NDK_REVISION" || return 1
  manifest_has clang "$CLANG_VERSION" || return 1
  manifest_has android_api 24 || return 1
  manifest_has source_date_epoch "$SOURCE_DATE_EPOCH" || return 1
  for abi in arm64-v8a x86_64; do
    local library="$OUTPUT_DIR/jniLibs/$abi/libsqlcipher.so"
    [[ -f "$library" ]] || return 1
    local expected actual
    expected=$(sed -n "s/^libsqlcipher\\.$abi\\.sha256=//p" \
      "$OUTPUT_DIR/BUILD-MANIFEST.txt")
    actual=$(sha256sum "$library" | awk '{print $1}')
    [[ -n "$expected" && "$actual" == "$expected" ]] || return 1
    verify_native_library "$library"
  done
  return 0
}

if existing_output_is_valid; then
  printf 'Source signatures and existing native build manifest verified; reusing matching generated libraries.\n'
  exit 0
fi

build_abi() {
  local abi=$1 openssl_target=$2 sql_host=$3 compiler=$4
  local root="$WORK_DIR/$abi" openssl_src openssl_out sql_src
  mkdir -p "$root/src" "$root/out/openssl/include" "$root/out/openssl/lib"
  tar -xzf "$OPENSSL_ARCHIVE" -C "$root/src"
  unzip -q "$SQLCIPHER_ARCHIVE" -d "$root/src"
  openssl_src="$root/src/openssl-4.1.1"
  openssl_out="$root/out/openssl"
  sql_src="$root/src/sqlcipher-4.21.0"

  (
    cd "$openssl_src"
    ./Configure "$openssl_target" -D__ANDROID_API__=24 no-shared \
      no-tests no-apps no-ssl no-docs -fPIC > "$root/openssl-configure.log" 2>&1
    make -j"$JOBS" build_libs > "$root/openssl-build.log" 2>&1
  )
  cp -a "$openssl_src/include/openssl" "$openssl_out/include/"
  cp "$openssl_src/libcrypto.a" "$openssl_out/lib/"

  local sql_cflags sql_ldflags
  sql_cflags="-O2 -fPIC -DSQLITE_HAS_CODEC -DSQLITE_TEMP_STORE=2 -DSQLITE_EXTRA_INIT=sqlcipher_extra_init -DSQLITE_EXTRA_SHUTDOWN=sqlcipher_extra_shutdown -DSQLCIPHER_CRYPTO_OPENSSL -DSQLITE_THREADSAFE=1 -I$openssl_out/include"
  sql_ldflags="-L$openssl_out/lib -Wl,-soname,libsqlcipher.so -Wl,--exclude-libs,ALL -Wl,-z,max-page-size=16384 -Wl,-z,relro -Wl,-z,now -Wl,--no-undefined -lcrypto -llog -ldl"
  (
    cd "$sql_src"
    env CC="$compiler" AR=llvm-ar RANLIB=llvm-ranlib \
      CFLAGS="$sql_cflags" LDFLAGS="$sql_ldflags" \
      ./configure --host="$sql_host" --disable-rpath --with-tempstore=yes \
      --fts5 --rtree > "$root/sqlcipher-configure.log" 2>&1
    make -j"$JOBS" > "$root/sqlcipher-build.log" 2>&1
  )
  mkdir -p "$WORK_DIR/output/jniLibs/$abi"
  cp "$sql_src/libsqlite3.so" "$WORK_DIR/output/jniLibs/$abi/libsqlcipher.so"
  cp "$openssl_out/lib/libcrypto.a" "$root/libcrypto.a"
  verify_native_library "$WORK_DIR/output/jniLibs/$abi/libsqlcipher.so"
}

mkdir -p "$WORK_DIR/output/assets/third_party_licenses"
build_abi arm64-v8a android-arm64 aarch64-linux-android "$ARM_CC"
build_abi x86_64 android-x86_64 x86_64-linux-android "$X64_CC"

SQLCIPHER_SOURCE="$WORK_DIR/x86_64/src/sqlcipher-4.21.0"
OPENSSL_SOURCE="$WORK_DIR/x86_64/src/openssl-4.1.1"
cp "$SQLCIPHER_SOURCE/LICENSE.txt" \
  "$WORK_DIR/output/assets/third_party_licenses/SQLCipher-LICENSE.txt"
cp "$OPENSSL_SOURCE/LICENSE.txt" \
  "$WORK_DIR/output/assets/third_party_licenses/OpenSSL-LICENSE.txt"

{
  printf 'format=Together-SQLCipher-Android-Build-v1\n'
  printf 'sqlcipher_version=4.21.0\n'
  printf 'sqlcipher_source_sha256=%s\n' "$SQLCIPHER_SHA256"
  printf 'sqlcipher_primary_fingerprint=%s\n' "$ZETETIC_PRIMARY_FINGERPRINT"
  printf 'sqlcipher_signing_fingerprint=%s\n' "$ZETETIC_SIGNING_FINGERPRINT"
  printf 'sqlcipher_signature=valid\n'
  printf 'openssl_version=4.1.1\n'
  printf 'openssl_source_sha256=%s\n' "$OPENSSL_SHA256"
  printf 'openssl_primary_fingerprint=%s\n' "$OPENSSL_PRIMARY_FINGERPRINT"
  printf 'openssl_signing_fingerprint=%s\n' "$OPENSSL_SIGNING_FINGERPRINT"
  printf 'openssl_signature=valid\n'
  printf 'ndk_revision=%s\n' "$NDK_REVISION"
  printf 'clang=%s\n' "$CLANG_VERSION"
  printf 'android_api=24\n'
  printf 'source_date_epoch=%s\n' "$SOURCE_DATE_EPOCH"
  printf 'sqlcipher_cflags=-O2 -fPIC -DSQLITE_HAS_CODEC -DSQLITE_TEMP_STORE=2 -DSQLITE_EXTRA_INIT=sqlcipher_extra_init -DSQLITE_EXTRA_SHUTDOWN=sqlcipher_extra_shutdown -DSQLCIPHER_CRYPTO_OPENSSL -DSQLITE_THREADSAFE=1\n'
  printf 'sqlcipher_ldflags=-Wl,-z,max-page-size=16384 -Wl,-z,relro -Wl,-z,now -Wl,--no-undefined; static libcrypto; Android liblog/libdl\n'
  for abi in arm64-v8a x86_64; do
    printf 'libsqlcipher.%s.sha256=%s\n' "$abi" \
      "$(sha256sum "$WORK_DIR/output/jniLibs/$abi/libsqlcipher.so" | awk '{print $1}')"
    printf 'libcrypto.%s.sha256=%s\n' "$abi" \
      "$(sha256sum "$WORK_DIR/$abi/libcrypto.a" | awk '{print $1}')"
  done
} > "$WORK_DIR/output/BUILD-MANIFEST.txt"

if [[ -e "$OUTPUT_DIR" ]]; then
  mv "$OUTPUT_DIR" "$WORK_DIR/previous-output"
fi
if ! mv "$WORK_DIR/output" "$OUTPUT_DIR"; then
  if [[ -e "$WORK_DIR/previous-output" ]]; then
    mv "$WORK_DIR/previous-output" "$OUTPUT_DIR"
  fi
  exit 5
fi
printf 'Verified SQLCipher 4.21.0 / SQLite 3.54.1 native libraries built for arm64-v8a and x86_64.\n'
printf 'Generated outputs: %s\n' "$OUTPUT_DIR"
