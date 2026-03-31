@props([
    'placeholder' => '검색어 입력...',
    'action' => '',
    'name' => 'search',
    'value' => '',
    'type' => 'all'
])

<form 
    class="flex items-center gap-2" 
    action="{{ $action }}" 
    method="GET" 
    x-data="{ 
        open: false, 
        searchType: '{{ $type }}',
        types: {
            all: '제목+본문',
            title: '제목',
            body: '본문',
            user: '작성자'
        }
    }"
>
    {{-- 실제 서버로 전송될 히든 필드 --}}
    <input type="hidden" name="search_type" :value="searchType">

    {{-- 커스텀 드롭다운 --}}
    <div class="relative inline-flex">
        <button
            class="inline-flex items-center justify-between w-32 h-[38px] px-3 py-2 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700/60 hover:border-gray-300 dark:hover:border-gray-600 rounded-xl shadow-sm text-sm font-medium text-gray-600 dark:text-gray-300 transition duration-150 ease-in-out"
            type="button"
            @click.prevent="open = !open"
            :aria-expanded="open"
        >
            <span x-text="types[searchType]"></span>
            <svg class="w-4 h-4 ml-1 fill-current text-gray-400 dark:text-gray-500 transition-transform duration-200" :class="open ? 'rotate-180 text-violet-500' : ''" viewBox="0 0 20 20">
                <path d="M5.293 7.293a1 1 0 011.414 0L10 10.586l3.293-3.293a1 1 0 111.414 1.414l-4 4a1 1 0 01-1.414 0l-4-4a1 1 0 010-1.414z" />
            </svg>
        </button>

        {{-- 드롭다운 리스트 --}}
        <div
            class="z-50 absolute top-full left-0 min-w-[140px] bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 shadow-lg rounded-xl mt-1 py-1.5 overflow-hidden"
            @click.outside="open = false"
            @keydown.escape.window="open = false"
            x-show="open"
            x-transition:enter="transition ease-out duration-200 transform"
            x-transition:enter-start="opacity-0 -translate-y-2 scale-95"
            x-transition:enter-end="opacity-100 translate-y-0 scale-100"
            x-transition:leave="transition ease-in duration-100 transform"
            x-transition:leave-start="opacity-100 scale-100"
            x-transition:leave-end="opacity-0 scale-95"
            x-cloak
        >
            <template x-for="(label, key) in types" :key="key">
                <button
                    type="button"
                    class="flex items-center w-full px-4 py-2 text-sm text-left transition-colors"
                    :class="searchType === key ? 'text-violet-600 font-bold bg-violet-50 dark:bg-violet-500/10' : 'text-gray-600 dark:text-gray-400 hover:bg-gray-50 dark:hover:bg-gray-700/50'"
                    @click="searchType = key; open = false;"
                >
                    <span x-text="label"></span>
                    <template x-if="searchType === key">
                        <svg class="w-4 h-4 ml-auto fill-current text-violet-500" viewBox="0 0 20 20">
                            <path d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" />
                        </svg>
                    </template>
                </button>
            </template>
        </div>
    </div>

    {{-- 입력창 부분 --}}
    <div class="relative group flex-1 min-w-[200px]">
        <label for="action-search" class="sr-only">Search</label>
        <input 
            id="action-search" 
            name="{{ $name }}"
            value="{{ $value }}"
            class="form-input w-full pl-9 h-[38px] bg-white dark:bg-gray-800 border-gray-200 dark:border-gray-700/60 rounded-xl transition-all" 
            type="search" 
            placeholder="{{ $placeholder }}" 
        />
        <button class="absolute inset-0 right-auto" type="submit" aria-label="Search">
            <svg class="shrink-0 fill-current text-gray-400 group-hover:text-gray-500 ml-3 mr-2" width="16" height="16" viewBox="0 0 16 16">
                <path d="M7 14c-3.86 0-7-3.14-7-7s3.14-7 7-7 7 3.14 7 7-3.14 7-7 7zM7 2C4.243 2 2 4.243 2 7s2.243 5 5 5 5-2.243 5-5-2.243-5-5-5z" />
                <path d="M15.707 14.293L13.314 11.9a8.019 8.019 0 01-1.414 1.414l2.393 2.393a.997.997 0 001.414 0 .999.999 0 000-1.414z" />
            </svg>
        </button>
    </div>
</form>