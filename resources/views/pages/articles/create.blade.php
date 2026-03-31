<x-app-layout>
    <div class="px-4 sm:px-6 lg:px-8 py-8 w-full max-w-[96rem] mx-auto">

        <!-- Page header -->
        <div class="mb-8">
            <h1 class="text-2xl md:text-3xl text-gray-800 dark:text-gray-100 font-bold">Create Article</h1>
        </div>

        <form action="{{ route('articles.store') }}" method="POST" enctype="multipart/form-data">
            @csrf

            <!-- 에러 메시지 표시 (디버깅용) -->
            @if ($errors->any())
                <div class="mb-4 p-4 bg-red-100 border border-red-400 text-red-700 rounded-lg">
                    <ul class="list-disc list-inside">
                        @foreach ($errors->all() as $error)
                            <li>{{ $error }}</li>
                        @endforeach
                    </ul>
                </div>
            @endif

            <div class="bg-white dark:bg-gray-800 shadow-xs rounded-xl mb-8 overflow-hidden">
                <!-- Panel Content (사이드바 제거 후 넓게 확장) -->
                <div class="grow">
                    <!-- Panel body -->
                    <div class="p-8 space-y-8">
                        <div>
                            <h2 class="text-2xl text-gray-800 dark:text-gray-100 font-bold mb-4">Post a new notice</h2>
                            <div class="text-sm text-gray-500">Please write the content of the article below.</div>
                        </div>

                        <!-- Title Input Section -->
                        <section>
                            <h3 class="text-xl leading-snug text-gray-800 dark:text-gray-100 font-bold mb-5">Article Title</h3>
                            <label class="sr-only" for="title">Title</label>
                            <input id="title" class="form-input w-full" name="title" type="text" placeholder="공지사항 제목을 입력해 주세요" required />
                        </section>

                        <!-- Content Input Section -->
                        <section>
                            <h3 class="text-xl leading-snug text-gray-800 dark:text-gray-100 font-bold mb-5">Article Body</h3>
                            <label class="sr-only" for="body">Content</label>
                            <!-- SunEditor 연동 - name을 'body'로 설정하여 컨트롤러와 맞춤 -->
                            <x-suneditor.sun-editor
                                id="body"
                                name="body"
                                placeholder="내용을 입력해주세요..."
                                height="300px" />
                        </section>

                        <!-- Attachments Section -->
                        <section x-data="{ files: [] }">
                            <h3 class="text-xl leading-snug text-gray-800 dark:text-gray-100 font-bold mb-5">Attachments</h3>
                            
                            <!-- Upload Area (Inspired by Receipts) -->
                            <div 
                                class="relative rounded-xl bg-gray-50 dark:bg-gray-700/20 border-2 border-dashed border-gray-300 dark:border-gray-700/60 p-8 text-center transition-all hover:bg-gray-100 dark:hover:bg-gray-700/30 group"
                                @dragover.prevent="$el.classList.add('border-indigo-500', 'bg-indigo-50', 'dark:bg-indigo-500/10')"
                                @dragleave.prevent="$el.classList.remove('border-indigo-500', 'bg-indigo-50', 'dark:bg-indigo-500/10')"
                                @drop.prevent="
                                    $el.classList.remove('border-indigo-500', 'bg-indigo-50', 'dark:bg-indigo-500/10');
                                    const droppedFiles = Array.from($event.dataTransfer.files);
                                    files = [...files, ...droppedFiles];
                                "
                            >
                                <input 
                                    type="file" 
                                    name="attachments[]" 
                                    id="attachments" 
                                    multiple 
                                    class="sr-only" 
                                    @change="
                                        const selectedFiles = Array.from($event.target.files);
                                        files = [...files, ...selectedFiles];
                                    "
                                >
                                
                                <label for="attachments" class="cursor-pointer">
                                    <div class="flex flex-col items-center justify-center">
                                        <div class="mb-4 p-3 rounded-full bg-white dark:bg-gray-800 shadow-sm border border-gray-200 dark:border-gray-700 group-hover:scale-110 transition-transform duration-200">
                                            <svg class="w-8 h-8 text-indigo-500" fill="none" stroke="currentColor" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"></path>
                                            </svg>
                                        </div>
                                        <p class="text-lg font-semibold text-gray-800 dark:text-gray-100 mb-1">Click to upload or drag and drop</p>
                                        <p class="text-sm text-gray-500 dark:text-gray-400">PNG, JPG, PDF, or Zip (Max. 10MB per file)</p>
                                    </div>
                                </label>
                            </div>

                            <!-- Selected Files List -->
                            <template x-if="files.length > 0">
                                <div class="mt-6 space-y-3">
                                    <div class="flex items-center justify-between mb-2">
                                        <h4 class="text-sm font-semibold text-gray-600 dark:text-gray-400 uppercase tracking-wider">Selected Files (<span x-text="files.length"></span>)</h4>
                                        <button type="button" @click="files = []" class="text-xs text-red-500 hover:text-red-600 font-medium">Remove All</button>
                                    </div>
                                    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                                        <template x-for="(file, index) in files" :key="index">
                                            <div class="flex items-center p-3 bg-white dark:bg-gray-700/40 rounded-lg border border-gray-200 dark:border-gray-700 shadow-sm">
                                                <div class="p-2 mr-3 bg-indigo-100 dark:bg-indigo-500/20 rounded text-indigo-600 dark:text-indigo-400">
                                                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.707 3H7a2 2 0 00-2 2v14a2 2 0 002 2z"></path>
                                                    </svg>
                                                </div>
                                                <div class="flex-1 min-w-0">
                                                    <p class="text-sm font-medium text-gray-800 dark:text-gray-100 truncate" x-text="file.name"></p>
                                                    <p class="text-xs text-gray-500 dark:text-gray-400" x-text="(file.size / 1024 / 1024).toFixed(2) + ' MB'"></p>
                                                </div>
                                                <button type="button" @click="files = files.filter((_, i) => i !== index)" class="ml-2 text-gray-400 hover:text-red-500 transition-colors">
                                                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                                                    </svg>
                                                </button>
                                            </div>
                                        </template>
                                    </div>
                                </div>
                            </template>
                        </section>
                    </div>

                    <!-- Panel footer -->
                    <footer>
                        <div class="flex flex-col px-6 py-5 border-t border-gray-200 dark:border-gray-700/60">
                            <div class="flex self-end">
                                <a href="{{ route('articles') }}" class="btn dark:bg-gray-800 border-gray-200 dark:border-gray-700/60 hover:border-gray-300 dark:hover:border-gray-600 text-gray-800 dark:text-gray-300">Cancel</a>
                                <button type="submit" class="btn bg-gray-900 text-gray-100 hover:bg-gray-800 dark:bg-gray-100 dark:text-gray-800 dark:hover:bg-white ml-3 font-medium">Save Notice</button>
                            </div>
                        </div>
                    </footer>
                </div>

            </div>
        </form>

    </div>
</x-app-layout>