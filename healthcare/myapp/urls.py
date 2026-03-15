
from django.urls import path

from myapp import views

urlpatterns = [
    path('loginpage/',views.loginpage),
    path('logins_post/',views.logins_post),
    path('logout_all/',views.logout_all),

    path('adminindex/', views.adminindex),
    path('hospitalhome/', views.hospitalhome),
    path('add_hospital_get/',views.add_hospital_get),
    path('add_hospital_post/',views.add_hospital_post),
    path('view_hospitals/',views.view_hospitals),
    path('edit_hospital/<id>',views.edit_hospital),
    path('edit_hospital_post/',views.edit_hospital_post),
    path('delete_hospital/<id>',views.delete_hospital),
    path('add_doctor_get/',views.add_doctor_get),
    path('add_doctor_post/', views.add_doctor_post),
    path('view_doctors/', views.view_doctors),
    path('edit_doctor_get/<id>',views.edit_doctor_get),
    path('edit_doctor_post/',views.edit_doctor_post),
    path('delete_doctor/<id>',views.delete_doctor),
    path('add_schedule_get/<id>',views.add_schedule_get),
    path('add_schedule_post/',views.add_schedule_post),
    path('view_schedule/<id>', views.view_schedule),
    path('edit_schedule_get/<id>', views.edit_schedule_get),
    path('edit_schedule_post/', views.edit_schedule_post),
    path('delete_schedule/<id>',views.delete_schedule),
    path('view_patients/',views.view_patients),
    path('view_feedback/', views.view_feedback),
    path('view_bookings/<id>',views.view_bookings),
    path('view_complaints/', views.view_complaints),
    path('send_reply/<int:id>', views.send_reply),
    path('send_reply_post/', views.send_reply_post),
    path('change_password/', views.change_password),
    path('change_password_post/', views.change_password_post),
    path('hospital_change_password/', views.hospital_change_password),
    path('hospital_change_password_post/', views.hospital_change_password_post),
    #####################################################
    # Doctor
    #####################################################
    path('doctorhome/',views.DoctorHome),
    path('view_doctor_profile/',views.view_doctor_profile),
    path('view_my_bookings/<id>', views.view_my_bookings),
    path('view_my_schedule/',views.view_my_schedule),
    path('view_my_feedback/',views.view_my_feedback),
    path('doctor_change_password/',views.doctor_change_password),
    path('doctor_change_password_post/',views.doctor_change_password_post),
    path('add_prescription_get/<id>',views.add_prescription_get),
    path('save_prescription/',views.save_prescription),
    path('doctor_view_prescriptions/<id>',views.view_prescriptions),
    path('download_prescription/<id>', views.download_prescription),

    #####################################################
    #patient
    #####################################################

    path('register_patient/',views.register_patient),
    path('userslogin/',views.userslogin),
    path('patient_view_nearby_hospitals/',views.patient_view_nearby_hospitals),
    path('patient_view_doctors/<id>',views.patient_view_doctors),
    path('patient_view_schedule/',views.patient_view_schedule),
    path('book_schedule/',views.book_schedule),
    path('patient_view_booking_status/',views.patient_view_booking_status),
    path('patient_send_feedback/',views.patient_send_feedback),
    path('patient_view_report/',views.patient_view_report),
    path('download_prescription_pdf/',views.download_prescription_pdf),
    path('user_add_diseases/', views.user_add_diseases),
    path('patient_view_complaints/', views.patient_view_complaints),
    path('patient_send_complaint/', views.patient_send_complaint),
    path('patient_change_password/', views.patient_change_password),

]
