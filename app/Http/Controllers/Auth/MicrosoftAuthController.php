<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\User;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Str;
use Laravel\Socialite\Facades\Socialite;

class MicrosoftAuthController extends Controller
{
    // MS 로그인 페이지로 리다이렉트
    public function redirectToMicrosoft()
    {
        return Socialite::driver('azure')->redirect();
    }

    // 로그인 성공 후 콜백 처리
    public function handleMicrosoftCallback()
    {
        $msUser = Socialite::driver('azure')->user();

        // 1. 사용자 확인 및 생성
        $user = User::updateOrCreate(
            [
                'email' => $msUser->email,
            ],
            [
                'name' => $msUser->name,
                'password' => bcrypt(Str::random(16)), // 비밀번호 임의 생성
                'email_verified_at' => now(),           // 이메일 인증 처리
            ]
        );

        // 2. 로그인 처리
        Auth::login($user);

        // 3. 대시보드로 이동
        return redirect()->route('dashboard');
    }
}
