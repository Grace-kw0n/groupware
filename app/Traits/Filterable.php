<?php

namespace App\Traits;

trait Filterable
{
    /**
     * 필터링 및 정렬 공통 스코프 (모듈화 버전)
     * 
     * @param bool $manualPaginated 수동 페이지네이션 적용 여부 (엑셀용)
     * @param array $relations 미리 불러올 관계 (with)
     * @param array $allowedSorts 정렬 허용 컬럼 (화이트리스트)
     */
    public function scopeApplyFilters($query, $request, $manualPaginated = false, $relations = [], $allowedSorts = [])
    {
        $search = $request->input('search');
        $searchType = $request->input('search_type', 'all');
        $sort = $request->input('sort', 'created_at');
        
        // 정렬 허용 리스트가 비어있으면 기본적인 컬럼 사용
        if (empty($allowedSorts)) {
            $allowedSorts = $this->allowedSorts ?? ['id', 'created_at'];
        }

        if (!in_array($sort, $allowedSorts)) {
            $sort = 'created_at';
        }
        
        $direction = $request->input('direction', 'desc') === 'asc' ? 'asc' : 'desc';

        // 관계(Relation) 로드
        if (!empty($relations)) {
            $query->with($relations);
        }

        // 검색 기능 적용 (Searchable 트레이트가 있어야 함)
        if (method_exists($this, 'scopeSearch')) {
            $query->search($search, $searchType);
        }

        // 정렬 적용
        $query->orderBy($sort, $direction);

        // 수동 페이지네이션 (엑셀 다운로드 등에서 한 페이지 분량만 필요할 때)
        if ($manualPaginated) {
            $perPage = defined('static::PER_PAGE') ? constant('static::PER_PAGE') : 10;
            $currentPage = (int) $request->input('page', 1);
            $query->offset(($currentPage - 1) * $perPage)
                  ->limit($perPage);
        }

        return $query;
    }
}
