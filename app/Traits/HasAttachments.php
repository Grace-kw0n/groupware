<?php

namespace App\Traits;

trait HasAttachments
{
    // 모델 초기화 시 attachments 컬럼을 자동으로 배열로 캐스팅
    public function initializeHasAttachments()
    {
        // casts : DB의 컬럼을 가져올 땐 자동으로 배열로 바꾸고, 저장할 땐 자동으로 JSON 문자열로 바꿔라 라고 미리 설정해두는 자동 통번역기
        $this->casts['attachments'] = 'array';
    }

    /**
     * 메타데이터 배열을 모델의 attachments 컬럼에 추가 저장
     */
    public function addAttachments(array $newFileData)
    {
        $current = $this->attachments ?? [];
        $this->attachments = array_merge($current, $newFileData);
        return $this->save();
    }

    /**
     * 경로(path)를 기반으로 특정 파일 데이터 삭제
     */
    public function removeAttachment(string $path)
    {
        $current = collect($this->attachments ?? []);
        $updated = $current->filter(fn($file) => $file['path'] !== $path);

        $this->attachments = $updated->values()->toArray();
        return $this->save();
    }
}
