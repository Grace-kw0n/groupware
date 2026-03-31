{{-- resources/views/components/excel-button.blade.php --}}
@props(['href'])

{{-- request()->query() 를 통해 현재 페이지의 검색/필터 조건을 다운로드 URL에 붙여줍니다 --}}
@php
$queryParams = http_build_query(request()->query());
$downloadUrl = $href . ($queryParams ? '?' . $queryParams : '');
@endphp

<a href="{{ $downloadUrl }}" title="엑셀 다운로드"
    {{ $attributes->merge(['class' => 'w-8 h-8 flex items-center justify-center text-gray-500/80 hover:text-gray-600 dark:text-gray-400/80 dark:hover:text-gray-300 hover:bg-gray-100 lg:hover:bg-gray-200 dark:hover:bg-gray-700/50 rounded-full transition duration-150']) }}>
    <span class="sr-only">엑셀 다운로드</span>
    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
    </svg>
</a>