<?php

namespace App\Traits;

trait Searchable
{
    /**
     * 공통 검색 스코프
     */
    public function scopeSearch($query, $search, $type = 'all')
    {
        return $query->when($search, function ($query) use ($search, $type) {
            // 모델에서 $searchable 필드를 정의하지 않았을 경우 기본값 설정
            $searchable = $this->searchable ?? ['title', 'body'];

            // 1. 작성자 검색 처리 (관계를 가지고 있는 모델일 경우)
            if ($type === 'user' && method_exists($this, 'user')) {
                return $query->whereHas('user', fn($q) => $q->where('name', 'like', "%{$search}%"));
            }

            // 2. 특정 필드 검색 (searchable 배열에 해당 키가 있는 경우)
            // 'title', 'body' 등이 검색 타입으로 들어왔을 때 처리
            if (in_array($type, $searchable)) {
                return $query->where($type, 'like', "%{$search}%");
            }

            // 3. 전체 검색 (기본값: 정의된 모든 필드에서 OR 검색)
            return $query->where(function ($q) use ($search, $searchable) {
                foreach ($searchable as $field) {
                    $q->orWhere($field, 'like', "%{$search}%");
                }
            });
        });
    }
}
