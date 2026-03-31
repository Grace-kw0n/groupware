@extends('layouts.pdf-base')

@section('title', $title)

@section('content')
<!-- 문서 제목 -->
<div class="mb-10 text-center">
    <h1 class="text-3xl font-bold text-gray-800 border-b-4 border-gray-900 inline-block px-4 pb-2">
        {{ $title }}
    </h1>
    <div class="mt-4 flex justify-between items-center text-sm text-gray-500 font-medium">
        <span>출력: 시스템 관리자</span>
        <span>작성일: {{ date('Y-m-d') }}</span>
    </div>
</div>

<!-- 범용 테이블 -->
<div class="bg-white shadow-sm rounded-xl overflow-hidden border border-gray-100">
    <table class="w-full text-left border-collapse">
        <thead class="bg-gray-50 border-b border-gray-100">
            <tr>
                @foreach($headers as $header)
                <th class="px-6 py-4 text-xs font-bold text-gray-700 uppercase tracking-wider">
                    {{ $header }}
                </th>
                @endforeach
            </tr>
        </thead>
        <tbody class="divide-y divide-gray-100">
            @foreach($data as $row)
            <tr class="hover:bg-gray-50/50 transition-colors">
                @foreach($row as $cell)
                <td class="px-6 py-4 text-sm text-gray-600">
                    {{ $cell }}
                </td>
                @endforeach
            </tr>
            @endforeach
        </tbody>
    </table>
</div>

@if(empty($data))
<div class="text-center py-20 bg-white rounded-xl border border-dashed border-gray-200">
    <p class="text-gray-400">데이터가 존재하지 않습니다.</p>
</div>
@endif

<div class="mt-8 text-center text-xs text-gray-400">
    © {{ date('Y') }} Example App. All rights reserved.
</div>
@endsection