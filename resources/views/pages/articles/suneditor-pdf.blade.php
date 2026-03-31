@extends('layouts.pdf-base')

@section('title', 'PDF 다운로드 - ' . $article->title)

@section('content')
<!-- 메인 컨텐츠 영역 (하얀 박스와 그림자, 둥근 모서리) -->
<div class="bg-white shadow-sm rounded-xl overflow-hidden py-8 px-10 border border-gray-100">

    <!-- Header: Title & Meta -->
    <div class="mb-8">
        <h1 class="text-3xl text-gray-800 font-bold mb-4">{{ $article->title }}</h1>
        <div class="flex items-center text-sm text-gray-500 font-medium whitespace-nowrap">
            <span class="mr-3">Author: {{ $article->user->name ?? 'Admin' }}</span>
            <span>Date: {{ $article->created_at->format('Y-m-d') }}</span>
        </div>
    </div>

    <hr class="border-gray-100 mb-8" />

    <!-- Body: Content Section -->
    <article class="sun-editor-editable prose max-w-none text-gray-800 min-h-[500px]">
        {!! $article->body !!}
    </article>

    <x-pdf.attachments :attachments="$article->attachments" />

</div>

<div class="mt-8 text-center text-xs text-gray-400">
    문서번호: ART-{{ $article->id }}-{{ date('YmdHis') }}
</div>
@endsection