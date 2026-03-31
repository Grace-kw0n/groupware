<x-app-layout>
    <div class="px-4 sm:px-6 lg:px-8 py-8 w-full max-w-[96rem] mx-auto">

        <!-- Page header -->
        <div class="sm:flex sm:justify-between sm:items-center mb-5">

            <!-- Left: Title -->
            <div class="mb-4 sm:mb-0">
                <h1 class="text-2xl md:text-3xl text-gray-800 dark:text-gray-100 font-bold">Articles</h1>
            </div>

            <!-- Right: Actions -->
            <div class="grid grid-flow-col sm:auto-cols-max justify-start sm:justify-end gap-2">

                <!-- Search form (Optional) -->
                <x-search-form placeholder="검색..." action="{{ route('articles') }}" name="search" :value="$search" :type="$searchType" />

                <!-- Create article button -->
                <a href="{{ route('articles.create') }}" class="btn bg-gray-900 text-gray-100 hover:bg-gray-800 dark:bg-gray-100 dark:text-gray-800 dark:hover:bg-white">
                    <svg class="fill-current shrink-0" width="16" height="16" viewBox="0 0 16 16">
                        <path d="M15 7H9V1c0-.6-.4-1-1-1S7 .4 7 1v6H1c-.6 0-1 .4-1 1s.4 1 1 1h6v6c0 .6.4 1 1 1s1-.4 1-1V9h6c.6 0 1-.4 1-1s-.4-1-1-1z" />
                    </svg>
                    <span class="ml-2">Create Article</span>
                </a>

            </div>

        </div>

        <!-- Table section -->
        <div class="bg-white dark:bg-gray-800 shadow-xs rounded-xl mb-8">
            <header class="px-5 py-4 border-b border-gray-100 dark:border-gray-700/60 flex justify-between items-center">
                <h2 class="font-semibold text-gray-800 dark:text-gray-100">Post List <span class="text-gray-400 dark:text-gray-500 font-medium">{{ $articles->total() }}</span></h2>
                <x-excel-button href="{{ route('articles.export', request()->all()) }}" />
            </header>

            <div class="overflow-x-auto">
                <table class="table-auto w-full dark:text-gray-300">
                    <!-- Table header -->
                    <thead class="text-xs font-semibold uppercase text-gray-500 dark:text-gray-400 bg-gray-50 dark:bg-gray-900/20 border-t border-b border-gray-100 dark:border-gray-700/60">
                        <tr>
                            <x-sortable-header column="title" :currentSort="$sort" :currentDirection="$direction">
                                Title
                            </x-sortable-header>
                            <!-- <th class="px-5 py-3 whitespace-nowrap">
                                <div class="font-semibold text-left">Author</div>
                            </th> -->
                            <x-sortable-header column="user_id" :currentSort="$sort" :currentDirection="$direction">
                                Author
                            </x-sortable-header>
                            <x-sortable-header column="created_at" :currentSort="$sort" :currentDirection="$direction">
                                Date
                            </x-sortable-header>
                            <th class="px-5 py-3 whitespace-nowrap text-right">
                                <div class="font-semibold text-gray-500">Actions</div>
                            </th>
                        </tr>
                    </thead>
                    <!-- Table body -->
                    <tbody class="text-sm divide-y divide-gray-100 dark:divide-gray-700/60">
                        @forelse($articles as $article)
                        <tr>
                            <td class="px-5 py-3 whitespace-nowrap">
                                <div class="font-medium text-sky-600 flex items-center">
                                    <a href="{{ route('articles.show', $article->id) }}">
                                        {{ $article->title ?? 'Untitled' }}
                                    </a>
                                    @if(!empty($article->attachments))
                                        <svg class="w-3.5 h-3.5 text-gray-400 ml-1.5 shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24" title="첨부파일 있음">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"></path>
                                        </svg>
                                    @endif
                                </div>
                            </td>
                            <td class="px-5 py-3 whitespace-nowrap">
                                <div class="flex items-center">
                                    <div class="font-medium text-gray-800 dark:text-gray-100">{{ $article->user->name ?? 'Unknown' }}</div>
                                </div>
                            </td>
                            <td class="px-5 py-3 whitespace-nowrap">
                                <div class="text-gray-500 dark:text-gray-400">{{ $article->created_at->format('Y-m-d H:i') }}</div>
                            </td>
                            <td class="px-5 py-3 whitespace-nowrap text-right">
                                <div class="flex items-center justify-end space-x-2">
                                    <!-- 수정 버튼 -->
                                    @can('update', $article)
                                    <a href="{{ route('articles.edit', $article->id) }}" class="text-gray-400 hover:text-gray-500 dark:text-gray-500 dark:hover:text-gray-400 rounded-full" title="수정">
                                        <span class="sr-only">Edit</span>
                                        <svg class="w-8 h-8 fill-current text-blue-500" viewBox="0 0 32 32">
                                            <path d="M19.7 8.3c-.4-.4-1-.4-1.4 0l-10 10c-.2.2-.3.4-.3.7v4c0 .6.4 1 1 1h4c.3 0 .5-.1.7-.3l10-10c.4-.4.4-1 0-1.4l-4-4zM12.6 22H10v-2.6l6-6 2.6 2.6-6 6zm7.4-7.4L17.4 12l1.6-1.6 2.6 2.6-1.6 1.6z" />
                                        </svg>
                                    </a>
                                    @endcan

                                    <!-- 삭제 버튼 -->
                                    @can('delete', $article)
                                    <form action="{{ route('articles.destroy', $article->id) }}" method="POST" onsubmit="return confirm('정말로 삭제하시겠습니까?');">
                                        @csrf
                                        @method('DELETE')
                                        <button type="submit" class="text-red-500 hover:text-red-600 rounded-full" title="삭제">
                                            <span class="sr-only">Delete</span>
                                            <svg class="w-8 h-8 fill-current" viewBox="0 0 32 32">
                                                <path d="M13 15h2v6h-2zM17 15h2v6h-2z" />
                                                <path d="M20 9c0-.6-.4-1-1-1h-6c-.6 0-1 .4-1 1v2H8v2h1v10c0 .6.4 1 1 1h12c.6 0 1-.4 1-1V13h1v-2h-4V9zm-6 1h4v1h-4v-1zm7 3v9H11v-9h10z" />
                                            </svg>
                                        </button>
                                    </form>
                                    @endcan
                                </div>
                            </td>
                        </tr>
                        @empty
                        <tr>
                            <td colspan="4" class="px-5 py-10 text-center text-gray-500 dark:text-gray-400 italic">
                                게시글을 찾을 수 없습니다.
                            </td>
                        </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>

            <!-- Pagination (Mockup) -->
            <div class="px-5 py-4 border-t border-gray-100 dark:border-gray-700/60">
                {{ $articles->links() }}
            </div>
        </div>

    </div>
</x-app-layout>