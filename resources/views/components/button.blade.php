<button {{ $attributes->merge(['type' => 'submit', 'class' => 'btn bg-gray-900 dark:bg-gray-100 hover:bg-gray-800 dark:hover:bg-white text-white dark:text-gray-800 transition']) }}>
    {{ $slot }}
</button>
