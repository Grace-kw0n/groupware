<x-authentication-layout>
    <h1 class="text-3xl text-gray-800 dark:text-gray-100 font-bold mb-6">{{ __('Confirm your Password') }}</h1>
    <!-- Form -->
    <form method="POST" action="{{ route('password.confirm') }}">
        @csrf
        <div>
            <x-label for="password" value="{{ __('Password') }}" />
            <x-input id="password" class="form-input w-full focus:ring-0 focus:ring-offset-0" type="password" name="password" required autocomplete="current-password" autofocus />
        </div>
        <div class="flex justify-end mt-6">
            <x-button>
                {{ __('Confirm') }}
            </x-button>
        </div>
    </form>
    <x-validation-errors class="mt-4" />
</x-authentication-layout>