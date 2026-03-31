@props([
    'attachments' => [],
])

@if(!empty($attachments))
<div class="mt-8 pt-8 border-t border-gray-100">
    <!-- 제목 섹션 -->
    <h3 class="text-sm font-semibold text-gray-400 uppercase tracking-widest mb-4 flex items-center">
        <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"></path></svg>
        Attachments ({{ count($attachments) }})
    </h3>

    <!-- 첨부파일 카드 목록 (그리드 레이아웃 적용) -->
    <div class="grid grid-cols-2 gap-4">
        @foreach($attachments as $file)
            <div class="flex items-center p-3 bg-gray-50 rounded-xl border border-gray-100 shadow-sm">
                <!-- 아이콘 영역 -->
                <div class="p-2 mr-3 bg-white rounded-lg shadow-xs">
                    @php
                        $isImage = str_starts_with($file['mime_type'] ?? '', 'image/');
                    @endphp
                    @if($isImage)
                        <svg class="w-5 h-5 text-indigo-500" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"></path></svg>
                    @else
                        <svg class="w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.707 3H7a2 2 0 00-2 2v14a2 2 0 002 2z"></path></svg>
                    @endif
                </div>

                <!-- 파일 정보 -->
                <div class="flex-1 min-w-0">
                    <p class="text-xs font-semibold text-gray-800 truncate" style="margin: 0;">{{ $file['name'] }}</p>
                    <p class="text-[10px] text-gray-400" style="margin: 0;">{{ number_format($file['size'] / 1024, 1) }} KB</p>
                </div>
            </div>
        @endforeach
    </div>
</div>
@endif