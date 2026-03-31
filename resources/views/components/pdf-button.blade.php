{{-- resources/views/components/pdf-button.blade.php --}}
@props(['href'])

{{-- request()->query() 를 통해 현재 페이지의 검색/필터 조건을 다운로드 URL에 붙여줍니다 --}}
@php
$queryParams = http_build_query(request()->query());
$downloadUrl = $href . ($queryParams ? '?' . $queryParams : '');
@endphp

<a href="{{ $downloadUrl }}" title="PDF 다운로드"
    {{ $attributes->merge(['class' => 'w-8 h-8 flex items-center justify-center text-gray-500/80 hover:text-red-500 dark:text-gray-400/80 dark:hover:text-red-400 hover:bg-red-50 lg:hover:bg-red-100 dark:hover:bg-red-900/30 rounded-full transition duration-150']) }}>
    <span class="sr-only">PDF 다운로드</span>
    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <!-- PDF 느낌이 나는 둥근 문서 아이콘 -->
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z"></path>
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 9h1.5m-1.5 3h3m-3 3h4.5"></path>
    </svg>
</a>
