@props(['column', 'currentSort', 'currentDirection'])

<th {{ $attributes->merge(['class' => 'px-5 py-3 whitespace-nowrap']) }}>
    <a href="{{ request()->fullUrlWithQuery(['sort' => $column, 'direction' => ($currentSort === $column && $currentDirection === 'asc') ? 'desc' : 'asc']) }}" 
       class="flex items-center space-x-1 group hover:text-gray-700 dark:hover:text-gray-200 transition-colors">
        <div class="font-semibold text-left uppercase text-xs text-gray-500 dark:text-gray-400 group-hover:text-gray-700 dark:group-hover:text-gray-200">{{ $slot }}</div>
        
        <div class="flex flex-col opacity-50 {{ $currentSort === $column ? 'opacity-100 text-indigo-500' : 'group-hover:opacity-100' }}">
            @if($currentSort === $column)
                @if($currentDirection === 'asc')
                    <svg class="w-2 h-2 fill-current" viewBox="0 0 10 6"><path d="M5 0L0 6h10z"/></svg>
                @else
                    <svg class="w-2 h-2 fill-current" viewBox="0 0 10 6"><path d="M5 6L0 0h10z"/></svg>
                @endif
            @else
                <svg class="w-2 h-2 fill-current opacity-20" viewBox="0 0 10 12"><path d="M5 0L0 6h10zM5 12L0 6h10z"/></svg>
            @endif
        </div>
    </a>
</th>
