"""
URL configuration for mywebsite project.

The `urlpatterns` list routes URLs to views. For more information please see:
    https://docs.djangoproject.com/en/6.0/topics/http/urls/
Examples:
Function views
    1. Add an import:  from my_app import views
    2. Add a URL to urlpatterns:  path('', views.home, name='home')
Class-based views
    1. Add an import:  from other_app.views import Home
    2. Add a URL to urlpatterns:  path('', Home.as_view(), name='home')
Including another URLconf
    1. Import the include() function: from django.urls import include, path
    2. Add a URL to urlpatterns:  path('blog/', include('blog.urls'))
"""

from django.contrib import admin
from django.urls import path
from django.http import HttpResponse, JsonResponse
import urllib.request
import json


def home(request):
    return HttpResponse("<h1 style='text-align:center; direction:rtl; color:#2c3e50; font-family:Arial;'>أهلاً بك في موقع Django لــ زينب 🚀 الأول!</h1>")


def add_cors(response):
    response["Access-Control-Allow-Origin"] = "*"
    response["Access-Control-Allow-Methods"] = "GET, OPTIONS"
    response["Access-Control-Allow-Headers"] = "Content-Type"
    return response


def get_location(request):
    if request.method == "OPTIONS":
        return add_cors(JsonResponse({}))

    lat = request.GET.get('lat')
    lng = request.GET.get('lng')

    if not lat or not lng:
        response = JsonResponse(
            {'error': 'lat and lng required'},
            status=400,
            json_dumps_params={'ensure_ascii': False}
        )
        return add_cors(response)

    url = f"https://nominatim.openstreetmap.org/reverse?lat={lat}&lon={lng}&format=json"
    req = urllib.request.Request(url, headers={'User-Agent': 'MapApp/1.0'})

    try:
        with urllib.request.urlopen(req) as api_response:
            data = json.loads(api_response.read())
            response = JsonResponse(
                {
                    'name': data.get('display_name', 'مكان غير معروف'),
                    'lat': lat,
                    'lng': lng,
                },
                json_dumps_params={'ensure_ascii': False}
            )
            return add_cors(response)
    except:
        response = JsonResponse(
            {'error': 'فشل جلب البيانات'},
            status=500,
            json_dumps_params={'ensure_ascii': False}
        )
        return add_cors(response)


urlpatterns = [
    path('admin/', admin.site.urls),
    path('', home),
    path('location/', get_location),
]