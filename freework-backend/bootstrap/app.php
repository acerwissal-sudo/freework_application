<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // Required for SPA Cookie Auth
        $middleware->statefulApi();
        
        // DO NOT exclude API from CSRF if you want security. 
        // Sanctum handles this via the X-XSRF-TOKEN header.
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        //
    })->create();