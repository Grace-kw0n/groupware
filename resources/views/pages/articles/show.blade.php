@push('styles')
<link href="https://cdn.jsdelivr.net/npm/suneditor@latest/dist/css/suneditor.min.css" rel="stylesheet">
@endpush

<x-app-layout>
    <div class="px-4 sm:px-6 lg:px-8 py-8 w-full max-w-[96rem] mx-auto">

        <!-- Page header -->
        <div class="mb-8">
            <h1 class="text-2xl md:text-3xl text-gray-800 dark:text-gray-100 font-bold">Article Details</h1>
            <x-pdf-button href="{{ route('articles.pdf', $article->id) }}" />
        </div>

        <div class="bg-white dark:bg-gray-800 shadow-xs rounded-xl mb-8 overflow-hidden">
            <!-- Panel Content (사이드바 제거 후 넓게 확장) -->
            <div class="grow">
                <!-- Panel body -->
                <div class="p-8 space-y-8">
                    <!-- Title & Meta -->
                    <div>
                        <h2 class="text-3xl text-gray-800 dark:text-gray-100 font-bold mb-4">{{ $article->title }}</h2>
                        <div class="flex items-center text-sm text-gray-500 font-medium">
                            <span class="mr-3">Author: {{ $article->user->name ?? 'Unknown' }}</span>
                            <span>Date: {{ $article->created_at->format('Y-m-d H:i') }}</span>
                        </div>
                    </div>

                    <hr class="border-gray-100 dark:border-gray-700/60" />

                    <!-- Content Section -->
                    <article class="sun-editor-editable prose max-w-none dark:prose-invert text-gray-800 dark:text-gray-100 mb-12">
                        {!! $article->body !!}
                    </article>

                    <!-- Attachments Section -->
                    @if(!empty($article->attachments))
                        <div class="mt-8 pt-8 border-t border-gray-100 dark:border-gray-700/60">
                            <h3 class="text-sm font-semibold text-gray-500 uppercase tracking-wider mb-4 flex items-center">
                                <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"></path></svg>
                                Attachments ({{ count($article->attachments) }})
                            </h3>
                            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
                                @foreach($article->attachments as $file)
                                    <div class="flex items-center p-3 bg-gray-50 dark:bg-gray-700/20 rounded-xl border border-gray-200 dark:border-gray-700 hover:border-indigo-300 dark:hover:border-indigo-500/50 transition-colors group">
                                        <div class="p-2 mr-3 bg-white dark:bg-gray-800 rounded-lg shadow-sm">
                                            @php
                                                $isImage = str_starts_with($file['mime_type'] ?? '', 'image/');
                                            @endphp
                                            @if($isImage)
                                                <svg class="w-5 h-5 text-indigo-500" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"></path></svg>
                                            @else
                                                <svg class="w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.707 3H7a2 2 0 00-2 2v14a2 2 0 002 2z"></path></svg>
                                            @endif
                                        </div>
                                        <div class="flex-1 min-w-0">
                                            <p class="text-sm font-medium text-gray-800 dark:text-gray-100 truncate" title="{{ $file['name'] }}">
                                                {{ $file['name'] }}
                                            </p>
                                            <p class="text-xs text-gray-500 dark:text-gray-400">
                                                {{ number_format($file['size'] / 1024, 1) }} KB
                                            </p>
                                        </div>
                                        <a href="{{ \Illuminate\Support\Facades\Storage::url($file['path']) }}" download="{{ $file['name'] }}" class="ml-2 p-2 text-gray-400 hover:text-indigo-500 transition-colors">
                                            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16v1a3 3 0 003 3h10a3 3 0 003-3v-1m-4-4l-4 4m0 0l-4-4m4 4V4"></path></svg>
                                        </a>
                                    </div>
                                @endforeach
                            </div>
                        </div>
                    @endif
                </div>

                <!-- Panel footer -->
                <footer>
                    <div class="flex flex-col px-6 py-5 border-t border-gray-200 dark:border-gray-700/60">
                        <div class="flex self-end">
                            <a href="{{ route('articles') }}" class="btn bg-white dark:bg-gray-800 border-gray-200 dark:border-gray-700/60 hover:border-gray-300 dark:hover:border-gray-600 text-gray-800 dark:text-gray-300">Back to List</a>
                            <a href="{{ route('articles.edit', $article->id)}}" class="btn bg-gray-900 text-gray-100 hover:bg-gray-800 dark:bg-gray-100 dark:text-gray-800 dark:hover:bg-white ml-3 font-medium">Edit Article</a>
                        </div>
                    </div>
                </footer>
            </div>

        </div>

    </div>
</x-app-layout>