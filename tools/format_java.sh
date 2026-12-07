#!/usr/bin/env bash
# Copyright 2026 Hot Path C++ Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# ==============================================================================
# Formats all Java source files in the target directory via google-java-format.
# File: tools/format_java.sh
# ==============================================================================
set -euo pipefail

FORMATTER_BIN="${0}.runfiles/_main/tools/google_java_format"
if [[ ! -x "${FORMATTER_BIN}" ]]; then
  FORMATTER_BIN="$(dirname "$0")/google_java_format"
fi

CHECK_MODE=false
TARGET_DIR=""
for arg in "$@"; do
  if [[ "${arg}" == "--check" ]]; then
    CHECK_MODE=true
  elif [[ -z "${TARGET_DIR}" ]]; then
    TARGET_DIR="${arg}"
  fi
done

if [[ -z "${TARGET_DIR}" ]]; then
  TARGET_DIR="${BUILD_WORKSPACE_DIRECTORY:-.}"
elif [[ -n "${BUILD_WORKSPACE_DIRECTORY:-}" && "${TARGET_DIR}" != /* ]]; then
  TARGET_DIR="${BUILD_WORKSPACE_DIRECTORY}/${TARGET_DIR}"
fi

mapfile -t JAVA_FILES < <(
  find "${TARGET_DIR}" -type f -name "*.java" -not -path "*/.*" -not -path "*/bazel-*/*" | sort
)

if [[ ${#JAVA_FILES[@]} -eq 0 ]]; then
  echo "No Java source files found in: ${TARGET_DIR}."
  exit 0
fi

if [[ "${CHECK_MODE}" == "true" ]]; then
  echo "Checking Google Java formatting for ${#JAVA_FILES[@]} files in: ${TARGET_DIR}..."
  "${FORMATTER_BIN}" --dry-run --set-exit-if-changed "${JAVA_FILES[@]}"
  echo "Java formatting check passed."
else
  echo "Formatting ${#JAVA_FILES[@]} Java source files in: ${TARGET_DIR}..."
  "${FORMATTER_BIN}" --replace "${JAVA_FILES[@]}"
  echo "Formatting completed successfully."
fi
