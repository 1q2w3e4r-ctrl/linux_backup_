#!/bin/bash

# 1. 설정: 백업 파일이 저장될 디렉터리 (원하는 경로로 수정 가능)
BACKUP_DIR="$HOME/backup_archive"

# 백업 디렉터리가 없으면 생성
if [ ! -d "$BACKUP_DIR" ]; then
    mkdir -p "$BACKUP_DIR"
fi

# 2. 사용자 입력 인자 처리
# 첫 번째 인자가 없으면 현재 디렉터리(.) 사용
TARGET_DIR=${1:-"."}

# 두 번째 인자가 없으면 30일 사용
DAYS=${2:-30}

# 대상 디렉터리가 존재하는지 확인
if [ ! -d "$TARGET_DIR" ]; then
    echo "오류: '$TARGET_DIR' 디렉터리가 존재하지 않습니다."
    exit 1
fi

# 3. 작업 시작 메시지
echo "대상: $TARGET_DIR | 기간: $DAYS일 이상 된 파일"
echo "백업 위치: $BACKUP_DIR"

# 4. 파일 찾기 및 처리
# -type f: 일반 파일만 대상
# -mtime +$DAYS: 수정된 지 $DAYS일 이상 된 파일
# -print0 / -0: 파일명에 공백이 있어도 안전하게 처리
FILES=$(find "$TARGET_DIR" -maxdepth 1 -type f -mtime +$DAYS)

if [ -z "$FILES" ]; then
    echo "조건에 맞는 파일이 없습니다."
    exit 0
fi

# 5. 압축 및 이동, 원본 삭제
# 날짜를 포함한 압축 파일 이름 생성
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE_NAME="backup_$TIMESTAMP.tar.gz"

# 파일을 압축 (tar의 --remove-files 옵션을 사용하면 압축 성공 후 원본 자동 삭제)
find "$TARGET_DIR" -maxdepth 1 -type f -mtime +$DAYS -print0 | \
    tar -cvzf "$BACKUP_DIR/$ARCHIVE_NAME" --remove-files --null -T -

echo "------------------------------------------"
echo "백업 완료: $ARCHIVE_NAME"
echo "원본 파일이 삭제되었습니다."
