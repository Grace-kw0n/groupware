<?php

namespace App\Http\Controllers;

use App\Exports\UniversalExport;
use Illuminate\Http\Request;
use App\Models\Customer;
use Maatwebsite\Excel\Excel;

class CustomerController extends Controller
{
    public function index()
    {
        $customers = Customer::simplePaginate(10);
        $customers_count = Customer::all()->count();
        return view('pages/ecommerce/customers', compact('customers', 'customers_count'));
    }
}
