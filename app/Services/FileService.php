<?php

namespace App\Services;

use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;

class FileService
{
    /**
     * 여러 파일 업로드 처리 및 메타데이터 배열 반환
     */
    public function storeMultiple(array $files, string $folder = 'attachments'): array
    {
        $metadata = [];
        foreach ($files as $file) {
            if ($file instanceof UploadedFile) {
                $metadata[] = $this->store($file, $folder);
            }
        }
        return $metadata;
    }

    /**
     * 단일 파일 저장 및 메타데이터 생성
     */
    public function store(UploadedFile $file, string $folder = 'attachments'): array
    {
        // 파일을 'public' 디스크에 저장 (원하는 경우 config에서 변경 가능)
        $path = $file->store($folder, 'public');

        return [
            'name' => $file->getClientOriginalName(),
            'path' => $path,
            'size' => $file->getSize(),
            'mime_type' => $file->getMimeType(),
            'uploaded_at' => now()->toDateTimeString(),
        ];
    }

    /**
     * 실제 스토리지에서 파일 삭제
     */
    public function delete(string $path): bool
    {
        if (Storage::disk('public')->exists($path)) {
            return Storage::disk('public')->delete($path);
        }
        return false;
    }
}
