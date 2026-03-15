import os
from datetime import datetime

from django.contrib import messages
from django.contrib.auth import authenticate, login, logout
from django.contrib.auth.decorators import login_required
from django.contrib.auth.models import User, Group
from django.core.files.storage import FileSystemStorage
from django.http import JsonResponse, FileResponse
from django.shortcuts import render, redirect


# Create your views here.
from django.views.decorators.csrf import csrf_exempt

from healthcare import settings
from myapp.models import *


def loginpage(request):
    return render(request, 'loginindex.html')

def logout_all(request):
    logout(request)
    return redirect('/myapp/loginpage/')

@login_required(login_url='/myapp/loginpage/')
def adminindex(request):
    return render(request,"ADMIN/adminindex.html")
def hospitalhome(request):
    return render(request,"HOSPITAL/hospitalhome.html")



def logins_post(request):
    username = request.POST['uname']
    password = request.POST['pwrd']
    user = authenticate(request, username=username, password=password)
    if user is not None:
        login(request, user)

        if user.groups.filter(name="Admin").exists():
            return redirect('/myapp/adminindex/')

        elif user.groups.filter(name="Doctor").exists():
            return redirect('/myapp/doctorhome/')
        elif user.groups.filter(name="Hospital").exists():
            return redirect('/myapp/hospitalhome/')

        else:
            messages.error(request, "User profile not found.")
            return redirect('/myapp/loginpage/')
    else:
        messages.error(request, "Invalid username or password.")
        return redirect('/myapp/loginpage/')


def add_hospital_get(request):
    return render(request, 'ADMIN/add_hospital.html')


def add_hospital_post(request):
    name = request.POST['name']
    latitude = request.POST['latitude']
    longitude = request.POST['longitude']
    place = request.POST['place']
    phone = request.POST['phone']
    email = request.POST['email']
    uname = request.POST['uname']
    pswd = request.POST['pswd']
    image = request.FILES['photo']

    fs = FileSystemStorage()
    fp = fs.save(image.name, image)

    if User.objects.filter(username=uname).exists():
        messages.warning(request, 'Username is already existing....')
        return redirect('/myapp/add_hospital_get/')

    if Hospital.objects.filter(Email=email).exists():
        messages.warning(request, 'Email is already existing....')
        return redirect('/myapp/add_hospital_get/')

    user = User.objects.create_user(username=uname, password=pswd)
    user.group = Group.objects.get(name='Hospital')
    user.groups.add(user.group)
    user.save()

    obj = Hospital()
    obj.LOGIN = user
    obj.name = name
    obj.latitude = latitude
    obj.longitude = longitude
    obj.place = place
    obj.Phoneno = phone
    obj.Email = email
    obj.photo = fp
    obj.save()

    messages.success(request, 'Successfully added')
    return redirect('/myapp/view_hospitals/')

def view_hospitals(request):
    obj = Hospital.objects.all()
    return render(request, 'ADMIN/view_hospital.html', {'data': obj})


def edit_hospital(request, id):
    obj = Hospital.objects.get(id=id)
    return render(request, 'ADMIN/edit_hospital.html', {'data': obj})


def edit_hospital_post(request):

    id = request.POST['id']
    name = request.POST['name']
    latitude = request.POST['latitude']
    longitude = request.POST['longitude']
    place = request.POST['place']
    phone = request.POST['phone']
    email = request.POST['email']

    obj = Hospital.objects.get(id=id)

    obj.name = name
    obj.latitude = float(latitude)
    obj.longitude = float(longitude)
    obj.place = place
    obj.Phoneno = phone
    obj.Email = email

    if 'photo' in request.FILES:
        image = request.FILES['photo']
        fs = FileSystemStorage()
        fp = fs.save(image.name, image)
        obj.photo = fp

    obj.save()

    messages.success(request, "Hospital Updated Successfully")
    return redirect('/myapp/view_hospitals/')


def delete_hospital(request, id):
    obj = User.objects.get(id=id)
    obj.delete()
    messages.success(request, "Hospital Deleted Successfully")
    return redirect('/myapp/view_hospitals/')



def view_complaints(request):
    obj = Complaint.objects.all().order_by('-id')
    return render(request, 'ADMIN/view_complaints.html', {'data': obj})


def send_reply(request, id):
    obj = Complaint.objects.get(id=id)
    return render(request, 'ADMIN/send_reply.html', {'data': obj})


from datetime import date

def send_reply_post(request):

    id = request.POST['id']
    reply = request.POST['reply']

    obj = Complaint.objects.get(id=id)
    obj.Reply = reply
    obj.Date = date.today()
    obj.save()

    return redirect('/myapp/view_complaints/')

def add_doctor_get(request):
    return render(request, 'HOSPITAL/add_doctor.html')


def add_doctor_post(request):
    fname=request.POST['fname']
    lname=request.POST['lname']
    gender=request.POST['gender']
    dept=request.POST['dep']
    quali=request.POST['qualification']
    exp=request.POST['exp']
    email=request.POST['email']
    phone=request.POST['phone']
    dob=request.POST['dob']
    place = request.POST['place']
    uname=request.POST['uname']
    pswd=request.POST['pswd']
    idproof=request.FILES['idproof']
    fs=FileSystemStorage()
    fp=fs.save(idproof.name,idproof)
    image = request.FILES['photo']
    fs1 = FileSystemStorage()
    fp1 = fs1.save(image.name, image)

    if User.objects.filter(username=uname).exists():
        messages.warning(request,'Username is already existing....')
        return redirect('/myapp/add_doctor_get/')

    if Doctor.objects.filter(Email=email).exists():
        messages.warning(request,'Email is already existing....')
        return redirect('/myapp/add_doctor_get/')

    user = User.objects.create_user(username=uname, password=pswd)

    user.group = Group.objects.get(name='Doctor')
    user.groups.add(user.group)
    user.save()

    obj=Doctor()
    obj.LOGIN=user
    obj.Firstname=fname
    obj.Lastname=lname
    obj.Department=dept
    obj.Qualification=quali
    obj.Exprience=exp
    obj.Email=email
    obj.place = place
    obj.Phoneno=phone
    obj.Gender=gender
    obj.Dob=dob
    obj.idproof=fp
    obj.photo=fp1
    obj.save()
    messages.success(request,'Successfully added')
    return redirect('/myapp/view_doctors/')

@login_required(login_url='/myapp/loginpage/')

def view_doctors(request):
    doctors = Doctor.objects.all()
    return render(request, "HOSPITAL/view_doctor.html", {"data": doctors})

def edit_doctor_get(request,id):
    request.session['id'] = id
    data = Doctor.objects.get(id=id)
    return render(request, 'HOSPITAL/edit_doctor.html', {'data':data})


def edit_doctor_post(request):
    doctor = Doctor.objects.get(id=request.session['id'])

    fname = request.POST['fname']
    lname = request.POST['lname']
    gender = request.POST['gender']
    place = request.POST['place']
    dept = request.POST['dep']
    quali = request.POST['qualification']
    exp = request.POST['exp']
    email = request.POST['email']
    phone = request.POST['phone']
    dob = request.POST['dob']

    doctor.Firstname = fname
    doctor.Lastname = lname
    doctor.Gender = gender
    doctor.place = place
    doctor.Department = dept
    doctor.Qualification = quali
    doctor.Exprience = exp
    doctor.Email = email
    doctor.Phoneno = phone
    doctor.Dob = dob


    if 'idproof' in request.FILES:
        idfile = request.FILES['idproof']
        fs = FileSystemStorage()
        filename = fs.save(idfile.name, idfile)
        doctor.idproof = filename

    if 'photo' in request.FILES:
        photo = request.FILES['photo']
        fs1 = FileSystemStorage()
        filename1 = fs1.save(photo.name, photo)
        doctor.photo = filename1

    doctor.save()

    messages.success(request, "Doctor details updated successfully!")
    return redirect('/myapp/view_doctors/')


def delete_doctor(request, id):
    doctor = Doctor.objects.get(id=id)

    user = User.objects.get(id=doctor.LOGIN.id)
    user.delete()
    doctor.delete()
    messages.success(request, "Doctor deleted successfully!")
    return redirect('/myapp/view_doctors/')

def add_schedule_get(request,id):
    request.session['id']=id
    return render(request, 'HOSPITAL/add_schedule.html')


def add_schedule_post(request):

    date = request.POST['date']
    start_time = request.POST['start_time']
    end_time = request.POST['end_time']

    doctor = Doctor.objects.get(id=request.session['id'])

    obj = Schedule()
    obj.Doctor = doctor
    obj.Date = date
    obj.Fromtime = start_time
    obj.Totime = end_time
    obj.Status = 'pending'
    obj.save()

    messages.success(request, "Schedule added successfully!")
    return redirect('/myapp/view_doctors/')

def view_schedule(request,id):
    schedules = Schedule.objects.filter(id=id)
    return render(request, "HOSPITAL/view_schedule.html", {"data": schedules})

def edit_schedule_get(request, id):
    request.session['sid'] = id
    schedule = Schedule.objects.get(id=id)
    doctors = Doctor.objects.all()
    return render(request, 'HOSPITAL/edit_schedule.html', {'data': schedule, 'doctors': doctors})


def edit_schedule_post(request):
    schedule = Schedule.objects.get(id=request.session['sid'])

    date = request.POST['date']
    start_time = request.POST['start_time']
    end_time = request.POST['end_time']
    schedule.date = date
    schedule.start_time = start_time
    schedule.end_time = end_time
    schedule.save()

    messages.success(request, "Schedule updated successfully!")
    return redirect(f'/myapp/view_schedule/{schedule.Doctor.id}')


def delete_schedule(request, id):
    schedule = Schedule.objects.get(id=id)
    schedule.delete()
    messages.success(request, "Schedule deleted successfully!")
    return redirect('/myapp/view_schedule/')

@login_required(login_url='/myapp/loginpage/')

def view_patients(request):
    patients = Patient.objects.all()
    return render(request, "ADMIN/view_patients.html", {"data": patients})

@login_required(login_url='/myapp/loginpage/')

def view_feedback(request):
    data = Doctor_fedback.objects.all()
    return render(request, 'HOSPITAL/view_feedback.html', {'data':data})

@login_required(login_url='/myapp/loginpage/')
def view_bookings(request, id):
    sh = Schedule.objects.filter(Doctor=id)

    data = Booking.objects.filter(Schedule__in=sh)

    return render(request, 'HOSPITAL/view_bookings.html', {'data': data})

@login_required
def change_password(request):
    return render(request, 'ADMIN/change_password.html')


@login_required
def change_password_post(request):
    if request.method == 'POST':
        current_password = request.POST['current_password']
        new_password = request.POST['new_password']
        confirm_password = request.POST['confirm_password']

        user = request.user

        if not user.check_password(current_password):
            messages.error(request, "Current password is incorrect")
            return redirect('/myapp/change_password/')

        if new_password != confirm_password:
            messages.error(request, "New password and confirm password do not match")
            return redirect('/myapp/change_password/')

        user.set_password(new_password)
        user.save()


        messages.success(request, "Password changed successfully")
        return redirect('/myapp/loginpage/')

    return redirect('/myapp/change_password/')




@login_required
def hospital_change_password(request):
    return render(request, 'HOSPITAL/change_password.html')


@login_required
def hospital_change_password_post(request):
    if request.method == 'POST':
        current_password = request.POST['current_password']
        new_password = request.POST['new_password']
        confirm_password = request.POST['confirm_password']

        user = request.user

        if not user.check_password(current_password):
            messages.error(request, "Current password is incorrect")
            return redirect('/myapp/hospital_change_password/')

        if new_password != confirm_password:
            messages.error(request, "New password and confirm password do not match")
            return redirect('/myapp/hospital_change_password/')

        user.set_password(new_password)
        user.save()


        messages.success(request, "Password changed successfully")
        return redirect('/myapp/loginpage/')

    return redirect('/myapp/change_password/')

############################################################################
# Doctor
############################################################################

@login_required(login_url='/myapp/loginpage/')
def DoctorHome(request):
    return render(request,"DOCTOR/doctorhome.html")

@login_required(login_url='/myapp/loginpage/')
def view_doctor_profile(request):
    uid = request.user.id
    doctor = Doctor.objects.get(LOGIN_id=uid)
    return render(request, "DOCTOR/view_profile.html", {"data": doctor})

@login_required(login_url='/myapp/loginpage/')
def view_my_schedule(request):
    uid = request.user.id
    doctor = Doctor.objects.get(LOGIN_id=uid)

    schedules = Schedule.objects.filter(Doctor=doctor)

    return render(request, "DOCTOR/view_schedule.html", {"data": schedules})

@login_required(login_url='/myapp/loginpage/')


def view_my_bookings(request, id):
    schedule = Schedule.objects.get(id=id)
    bookings = Booking.objects.filter(Schedule=schedule)

    booking_list = []
    for b in bookings:
        has_prescription = Prescriptionn.objects.filter(BookingDoctor=b).exists()
        booking_list.append({
            'booking': b,
            'has_prescription': has_prescription
        })

    return render(request,"DOCTOR/view_bookings.html",{"data": booking_list})


@login_required(login_url='/myapp/loginpage/')
def view_my_feedback(request):
    uid = request.user.id
    doctor = Doctor.objects.get(LOGIN_id=uid)
    feedbacks = Doctor_fedback.objects.filter(Doctor=doctor)
    return render(request, "DOCTOR/view_feedback.html", {"data": feedbacks})

def add_prescription_get(request,id):
    request.session['id']=id
    return render(request,'DOCTOR/add_prescription.html')


def save_prescription(request):
    if request.method == "POST":
        booking_id = request.session['id']
        prescription = request.POST.get("prescription")
        report = request.POST.get("report")

        # Get booking object to fetch patient & doctor details
        booking = Booking.objects.get(id=booking_id)


        Prescriptionn.objects.create(
            BookingDoctor_id=booking_id,
            Prescription=prescription,
            Report=report,
            Date=datetime.now().date()
        )

        messages.success(request, "Prescription saved in DB + Blockchain")
        return redirect("/myapp/view_my_schedule/")



def view_prescriptions(request,id):
    booking = Booking.objects.get(id=id)
    pre = Prescriptionn.objects.filter(BookingDoctor=booking)
    return render(request,'DOCTOR/view_prescription.html',{'data':pre})

from django.http import HttpResponse
from reportlab.pdfgen import canvas
from io import BytesIO
from .models import Prescriptionn

def download_prescription(request, id):
    prescription = Prescriptionn.objects.get(id=id)

    buffer = BytesIO()
    p = canvas.Canvas(buffer)

    p.drawString(100, 800, "Prescription Report")
    p.drawString(100, 770, f"Doctor Name: {prescription.BookingDoctor.Schedule.Doctor.Firstname} {prescription.BookingDoctor.Schedule.Doctor.Lastname}")
    p.drawString(100, 740, f"Date: {prescription.Date}")
    p.drawString(100, 710, f"Prescription: {prescription.Prescription}")
    p.drawString(100, 680, f"Report: {prescription.Report}")

    p.showPage()
    p.save()

    buffer.seek(0)
    return HttpResponse(buffer, content_type='application/pdf')




@login_required
def doctor_change_password(request):
    return render(request, 'DOCTOR/change_password.html')


@login_required
def doctor_change_password_post(request):
    if request.method == 'POST':
        current_password = request.POST['current_password']
        new_password = request.POST['new_password']
        confirm_password = request.POST['confirm_password']

        user = request.user

        if not user.check_password(current_password):
            messages.error(request, "Current password is incorrect")
            return redirect('/myapp/change_password/')

        if new_password != confirm_password:
            messages.error(request, "New password and confirm password do not match")
            return redirect('/myapp/change_password/')

        user.set_password(new_password)
        user.save()


        messages.success(request, "Password changed successfully")
        return redirect('/myapp/loginpage/')

    return redirect('/myapp/change_password/')



############################################################################
# patient
############################################################################

def register_patient(request):
    fname = request.POST['Firstname']
    lname = request.POST['Lastname']
    gender = request.POST['Gender']
    phoneno = request.POST['Phoneno']
    dob = request.POST['Dob']
    email = request.POST['Email']

    uname = request.POST['username']
    pswd = request.POST['password']

    photo_file = request.FILES.get('photo')
    fs_photo = FileSystemStorage()
    photo_path = fs_photo.save(photo_file.name, photo_file)

    if User.objects.filter(username=uname).exists():
        return JsonResponse({'success': False, 'message': 'Username is already existing....'})

    if Doctor.objects.filter(Email=email).exists():
        return JsonResponse({'success': False, 'message': 'Email is already existing....'})


    user = User.objects.create_user(username=uname, password=pswd)
    group = Group.objects.get(name='Patient')
    user.groups.add(group)
    user.save()

    patient = Patient()
    patient.LOGIN = user
    patient.Firstname = fname
    patient.Lastname = lname
    patient.Gender = gender
    patient.Phoneno = phoneno
    patient.Dob = dob
    patient.Email = email
    patient.photo = photo_path

    patient.save()

    return JsonResponse({'success': True, 'message': 'Patient registered successfully'})

def userslogin(request):
    username = request.POST['uname']
    password = request.POST['pswd']
    latitude = request.POST.get('latitude')
    longitude = request.POST.get('longitude')

    user = authenticate(request, username=username, password=password)

    if user is not None:
        login(request, user)

        if user.groups.filter(name="Patient").exists():

            patient = Patient.objects.get(LOGIN=user)
            patient.latitude = latitude
            patient.longitude = longitude
            patient.save()
            return JsonResponse({
                'success': True,
                'message': 'Patient logged in successfully',
                'login_id': user.id
            })
        else:
            return JsonResponse({'success': False, 'message': "User profile not found."})
    else:
        return JsonResponse({'success': False, 'message': "Invalid username or password."})


def patient_view_nearby_hospitals(request):

    login_id = request.POST['login_id']
    search = request.POST['search']

    patient = Patient.objects.get(LOGIN_id=login_id)

    user_lat = float(patient.latitude)
    user_lon = float(patient.longitude)

    hospitals = Hospital.objects.all()

    if search != "":
        hospitals = hospitals.filter(name__icontains=search)

    hospital_list = []

    import math

    for hosp in hospitals:

        if hosp.latitude and hosp.longitude:

            lat2 = float(hosp.latitude)
            lon2 = float(hosp.longitude)

            R = 6371

            dLat = math.radians(lat2 - user_lat)
            dLon = math.radians(lon2 - user_lon)

            a = (math.sin(dLat/2) ** 2 +
                 math.cos(math.radians(user_lat)) *
                 math.cos(math.radians(lat2)) *
                 math.sin(dLon/2) ** 2)

            c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))

            distance = R * c

            hospital_list.append({
                "id": hosp.id,
                "name": hosp.name,
                "place": hosp.place,
                "Phoneno": hosp.Phoneno,
                "Email": hosp.Email,
                "photo": hosp.photo.url if hosp.photo else "",
                "distance": round(distance, 2),
                'latitude':hosp.latitude,
                'longitude':hosp.longitude,
            })

    hospital_list.sort(key=lambda x: x["distance"])

    return JsonResponse({
        "success": True,
        "hospitals": hospital_list
    })


def patient_view_doctors(request,id):
    hid=Hospital.objects.get(id=id)
    doctors = Doctor.objects.all()
    doctor_list = []

    for doc in doctors:
        doctor_list.append({
            "id": doc.id,
            "Firstname": doc.Firstname,
            "Lastname": doc.Lastname,
            "place": doc.place,
            "Department": doc.Department,
            "Qualification": doc.Qualification,
            "Exprience": doc.Exprience,
            "Email": doc.Email,
            "Phoneno": doc.Phoneno,
            "Gender": doc.Gender,
            "Dob": doc.Dob.strftime("%Y-%m-%d"),
            "photo": doc.photo.url if doc.photo else "",
            "idproof": doc.idproof.url if doc.idproof else "",
        })

    return JsonResponse({"success": True, "doctors": doctor_list})



def patient_view_schedule(request):
    doctor_id = request.POST['did']
    schedules = Schedule.objects.filter(Doctor_id=doctor_id)

    schedule_list = []
    for s in schedules:
        schedule_list.append({
            "id": s.id,
            "Date": s.Date.strftime("%Y-%m-%d"),
            "Fromtime": s.Fromtime.strftime("%H:%M"),
            "Totime": s.Totime.strftime("%H:%M"),
            "Status": s.Status,
        })

    return JsonResponse({"success": True,"schedules": schedule_list})


def book_schedule(request):
    sid = request.POST['sid']
    pid = request.POST['pid']
    print(pid,'=====================================jhbjhknm ')

    schedule = Schedule.objects.get(id=sid)
    patient = Patient.objects.get(LOGIN_id=pid)

    if Booking.objects.filter(Schedule=schedule, Patient=patient).exists():
        return JsonResponse({'success': False, 'message': 'Already Booked'})

    booking = Booking()
    booking.Schedule = schedule
    booking.Patient = patient
    booking.Status = "Booked"
    booking.Date = datetime.now().date()
    booking.save()

    return JsonResponse({'success': True})



#
# def patient_view_booking_status(request):
#     pid = request.POST['pid']
#
#     patient = Patient.objects.get(LOGIN=pid)
#     bookings = Booking.objects.filter(Patient=patient)
#
#     result = []
#     for b in bookings:
#         result.append({
#             'id': b.id,
#             'Doctor_id':b.Schedule.Doctor.id,
#             'Date': str(b.Date),
#             'Status': b.Status,
#             'ScheduleDate': str(b.Schedule.Date),
#             'Fromtime': str(b.Schedule.Fromtime),
#             'Totime': str(b.Schedule.Totime),
#             'Doctor': f"{b.Schedule.Doctor.Firstname} {b.Schedule.Doctor.Lastname}",
#             'Department': b.Schedule.Doctor.Department,
#         })
#
#     return JsonResponse({'success': True, 'bookings': result})


def patient_send_feedback(request):
    pid = request.POST['pid']
    did = request.POST['did']
    feedback = request.POST['feedback']
    rating = request.POST['rating']

    patient = Patient.objects.get(LOGIN=pid)
    doctor = Doctor.objects.get(id=did)

    fb = Doctor_fedback()
    fb.Patient = patient
    fb.Doctor = doctor
    fb.Feedbacks = feedback
    fb.Date = str(datetime.now().date())
    fb.Rating = rating
    fb.save()

    return JsonResponse({'success': True, 'message': 'Feedback submitted'})


def patient_view_report(request):
    booking_id = request.POST['booking_id']
    pres = Prescriptionn.objects.filter(
        BookingDoctor_id=booking_id
    ).first()

    return JsonResponse({
        "success": True,
        "prescription": pres.Prescription,
        "report": pres.Report,
        "date": pres.Date.strftime("%Y-%m-%d")
    })




#
# def download_prescription_pdf(request):
#     booking_id = request.POST.get('booking_id')
#
#     pres = Prescriptionn.objects.filter(
#         BookingDoctor_id=booking_id
#     ).order_by('-Date').first()
#
#     if not pres:
#         return JsonResponse({
#             "success": False,
#             "message": "No prescription found"
#         })
#
#     # 📂 Create media/prescriptions folder if not exists
#     pdf_dir = os.path.join(settings.MEDIA_ROOT, "prescriptions")
#     os.makedirs(pdf_dir, exist_ok=True)
#
#     pdf_name = f"prescription_{booking_id}.pdf"
#     pdf_path = os.path.join(pdf_dir, pdf_name)
#
#     # 🧾 Create PDF
#     c = canvas.Canvas(pdf_path)
#     c.setFont("Helvetica", 12)
#
#     c.drawString(100, 750, "Medical Prescription")
#     c.drawString(100, 720, f"Date: {pres.Date}")
#     c.drawString(100, 690, "------------------------------------")
#
#     c.drawString(100, 660, f"Prescription:")
#     c.drawString(120, 630, pres.Prescription)
#
#     c.drawString(100, 590, "Report:")
#     c.drawString(120, 560, pres.Report)
#
#     c.save()
#
#     return JsonResponse({
#         "success": True,
#         "pdf_url": settings.MEDIA_URL + "prescriptions/" + pdf_name
#     })
#

@csrf_exempt
def download_prescription_pdf(request):
    if request.method != "POST":
        return JsonResponse({"success": False, "message": "POST required"})

    booking_id = request.POST.get('booking_id')
    if not booking_id:
        return JsonResponse({"success": False, "message": "Booking ID required"})

    pres = Prescriptionn.objects.filter(
        BookingDoctor_id=booking_id
    ).order_by('-Date').first()

    if not pres:
        return JsonResponse({"success": False, "message": "No prescription found"})

    pdf_dir = os.path.join(settings.MEDIA_ROOT, "prescriptions")
    os.makedirs(pdf_dir, exist_ok=True)

    pdf_name = f"prescription_{booking_id}.pdf"
    pdf_path = os.path.join(pdf_dir, pdf_name)

    c = canvas.Canvas(pdf_path)
    c.setFont("Helvetica-Bold", 16)
    c.drawString(180, 800, "Medical Prescription")

    c.setFont("Helvetica", 12)
    c.drawString(50, 760, f"Date: {pres.Date}")

    c.line(50, 745, 550, 745)

    y = 710
    c.setFont("Helvetica-Bold", 12)
    c.drawString(50, y, "Prescription:")
    y -= 20

    c.setFont("Helvetica", 12)
    for line in pres.Prescription.split('\n'):
        c.drawString(70, y, line)
        y -= 18

    y -= 10
    c.setFont("Helvetica-Bold", 12)
    c.drawString(50, y, "Doctor Report:")
    y -= 20

    c.setFont("Helvetica", 12)
    for line in pres.Report.split('\n'):
        c.drawString(70, y, line)
        y -= 18

    c.save()

    pdf_url = request.build_absolute_uri(
        settings.MEDIA_URL + "prescriptions/" + pdf_name
    )

    return JsonResponse({
        "success": True,
        "pdf_url": pdf_url
    })


def patient_view_booking_status(request):
    pid = request.POST['pid']
    patient = Patient.objects.get(LOGIN=pid)
    bookings = Booking.objects.filter(Patient=patient)

    result = []
    for b in bookings:
        has_report = Prescriptionn.objects.filter(
            BookingDoctor=b
        ).exists()

        result.append({
            'id': b.id,
            'Doctor_id': b.Schedule.Doctor.id,
            'Date': str(b.Date),
            'Status': b.Status,
            'ScheduleDate': str(b.Schedule.Date),
            'Fromtime': str(b.Schedule.Fromtime),
            'Totime': str(b.Schedule.Totime),
            'Doctor': f"{b.Schedule.Doctor.Firstname} {b.Schedule.Doctor.Lastname}",
            'Department': b.Schedule.Doctor.Department,
            'has_report': has_report
        })

    return JsonResponse({'success': True, 'bookings': result})

# from joblib import load
#
# def user_add_diseases(request):
#     a = request.POST['a']
#     print(a)
#     c=a.split(",")
#
#
#     m=[]
#
#     for i in c:
#         try:
#             m.append(int(i))
#         except:
#             pass
#     print(m)
# # from joblib import load
#
#         # Load pre-trained model
#     clf = load(str(r"C:\healthcare\saved_model\random_forest.joblib"))
#     result = clf.predict([m])
#     print(f"Predicted Disease: {result}")
#
#     return JsonResponse({'status': 'ok','l':result[0]})
#





#
#
# from joblib import load
# from django.http import JsonResponse
# import google.generativeai as genai
#
#
# def user_add_diseases(request):
#     a = request.POST['a']
#     c = a.split(",")
#
#     m = []
#     for i in c:
#         try:
#             m.append(int(i))
#         except:
#             pass
#
#     # Load your trained Random Forest model
#     clf = load(r"C:\healthcare\saved_model\random_forest.joblib")
#     result = clf.predict([m])
#     predicted_disease = result[0]
#
#
#     # Configure your Gemini API key
#     genai.configure(api_key="AIzaSyBRxYMQx9PTF_-TaEubtc2fYRS9Pt4uls8")
#
#     model = genai.GenerativeModel("gemini-2.5-flash")
#     prompt = f"""
#            A machine learning model predicted the disease as: {predicted_disease}.
#            Based on common medical knowledge, briefly verify and explain this prediction.
#            """
#
#     response = model.generate_content(prompt)
#
#     gemini_explanation = response.text
#
#     return JsonResponse({
#         'status': 'ok',
#         'predicted_disease': predicted_disease,
#         'gemini_analysis': gemini_explanation
#     })



#
#
# from joblib import load
# from django.http import JsonResponse
# import pandas as pd
# import google.generativeai as genai
#
#
# def user_add_diseases(request):
#     try:
#         selected_symptoms_str = request.POST.get('a', '')
#         user_symptoms = [s.strip() for s in selected_symptoms_str.split(",") if s]
#
#         # Load model and get the exact order of 132 symptoms it expects
#         clf = load(r"C:\healthcare\saved_model\random_forest.joblib")
#         feature_names = clf.feature_names_in_
#
#         # 2. Create a row of zeros for all 132 symptoms
#         # Use a dictionary to ensure names match exactly
#         input_dict = {feature: 0 for feature in feature_names}
#
#         # 3. Set value to 1 only if the symptom name matches
#         for symptom in user_symptoms:
#             # Standardize: lowercase and replace spaces with underscores (common in datasets)
#             formatted_symptom = symptom.lower().replace(" ", "_")
#             if formatted_symptom in input_dict:
#                 input_dict[formatted_symptom] = 1
#
#         # 4. Convert dictionary to DataFrame with correct column order
#         input_df = pd.DataFrame([input_dict], columns=feature_names)
#
#         # Predict
#         result = clf.predict(input_df)
#         predicted_disease = result[0]
#
#         # ---------- Gemini Integration ----------
#         genai.configure(api_key="AIzaSyBRxYMQx9PTF_-TaEubtc2fYRS9Pt4uls8")
#
#         model = genai.GenerativeModel("gemini-2.5-flash")
#
#         prompt = f"""
#         A machine learning model predicted the disease as: {predicted_disease}.
#         Based on general medical knowledge, briefly verify and explain this condition.
#         Keep the explanation simple and short.
#         """
#
#         response = model.generate_content(prompt)
#         gemini_explanation = response.text if response.text else "No explanation generated."
#
#         return JsonResponse({
#             'status': 'ok',
#             'predicted_disease': predicted_disease,
#             'gemini_analysis': gemini_explanation
#         })
#
#     except Exception as e:
#         return JsonResponse({
#             'status': 'error',
#             'message': str(e)
#         })
#







from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from .models import Complaint, Patient


@csrf_exempt
def patient_send_complaint(request):
    patient_id = request.POST['patient_id']
    complaints = request.POST['complaints']

    patient = Patient.objects.get(LOGIN=patient_id)

    complaint = Complaint.objects.create(
        Patient=patient,
        Complaints=complaints,
        Reply="Pending",
        Date=datetime.now().date()
    )

    return JsonResponse({'success': True, 'message': 'Complaint sent successfully'})


@csrf_exempt
def patient_view_complaints(request):
    patient_id = request.POST['patient_id']
    complaints = Complaint.objects.filter(Patient__LOGIN=patient_id).order_by('-Date')

    complaint_list = []
    for c in complaints:
        complaint_list.append({
            "id": c.id,
            "Complaints": c.Complaints,
            "Reply": c.Reply,
            "Date": c.Date.strftime("%Y-%m-%d")
        })

    return JsonResponse({"success": True, "complaints": complaint_list})



# from django.contrib.auth.decorators import login_required
# from django.http import JsonResponse
#
# @login_required
# def patient_change_password(request):
#     current_password = request.POST['current_password']
#     new_password = request.POST['new_password']
#     confirm_password = request.POST['confirm_password']
#
#     user = User.objects.get(id=request.POST['patient_id'])
#
#     if not user.check_password(current_password):
#         return JsonResponse({
#             "success": False,
#             "message": "Current password is incorrect"
#         })
#
#     if new_password != confirm_password:
#         return JsonResponse({
#             "success": False,
#             "message": "New password and confirm password do not match"
#         })
#
#     user.set_password(new_password)
#     user.save()
#
#     return JsonResponse({
#         "success": True,
#         "message": "Password changed successfully"
#     })










from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.contrib.auth.models import User

@csrf_exempt
def patient_change_password(request):

    if request.method != "POST":
        return JsonResponse({
            "success": False,
            "message": "Invalid request method"
        })

    try:
        current_password = request.POST.get('current_password')
        new_password = request.POST.get('new_password')
        confirm_password = request.POST.get('confirm_password')
        patient_id = request.POST.get('patient_id')

        user = User.objects.get(id=patient_id)

        if not user.check_password(current_password):
            return JsonResponse({
                "success": False,
                "message": "Current password is incorrect"
            })

        if new_password != confirm_password:
            return JsonResponse({
                "success": False,
                "message": "New password and confirm password do not match"
            })

        user.set_password(new_password)
        user.save()

        return JsonResponse({
            "success": True,
            "message": "Password changed successfully"
        })

    except User.DoesNotExist:
        return JsonResponse({
            "success": False,
            "message": "User not found"
        })

    except Exception as e:
        return JsonResponse({
            "success": False,
            "message": str(e)
        })


import os
import pandas as pd
from joblib import load
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from .models import Doctor

# --- Configuration ---
# Ensure your paths are absolute to avoid FileNotFoundError
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODEL_PATH = os.path.join(BASE_DIR, 'saved_model', 'random_forest.joblib')

# Load model once globally
clf = load(MODEL_PATH)
MODEL_FEATURES = clf.feature_names_in_

# --- Full Disease-to-Department Mapping ---
DISEASE_TO_DEPT = {
    "Fungal infection": "Dermatologist",
    "Allergy": "Allergist",
    "GERD": "Gastroenterologist",
    "Chronic cholestasis": "Hepatologist",
    "Drug Reaction": "Allergist",
    "Peptic ulcer diseae": "Gastroenterologist",
    "AIDS": "Infectious Disease Specialist",
    "Diabetes": "Endocrinologist",
    "Gastroenteritis": "Gastroenterologist",
    "Bronchial Asthma": "Pulmonologist",
    "Hypertension": "Cardiologist",
    "Migraine": "Neurologist",
    "Cervical spondylosis": "Orthopedist",
    "Paralysis (brain hemorrhage)": "Neurologist",
    "Jaundice": "Hepatologist",
    "Malaria": "Infectious Disease Specialist",
    "Chicken pox": "Infectious Disease Specialist",
    "Dengue": "Infectious Disease Specialist",
    "Typhoid": "Infectious Disease Specialist",
    "hepatitis A": "Hepatologist",
    "Hepatitis B": "Hepatologist",
    "Hepatitis C": "Hepatologist",
    "Hepatitis D": "Hepatologist",
    "Hepatitis E": "Hepatologist",
    "Alcoholic hepatitis": "Hepatologist",
    "Tuberculosis": "Pulmonologist",
    "Common Cold": "General Physician",
    "Pneumonia": "Pulmonologist",
    "Dimorphic hemmorhoids(piles)": "Proctologist",
    "Heart attack": "Cardiologist",
    "Varicose veins": "Vascular Surgeon",
    "Hypothyroidism": "Endocrinologist",
    "Hyperthyroidism": "Endocrinologist",
    "Hypoglycemia": "Endocrinologist",
    "Osteoarthristis": "Orthopedist",
    "Arthritis": "Rheumatologist",
    "(vertigo) Paroymsal  Positional Vertigo": "ENT Specialist",
    "Acne": "Dermatologist",
    "Urinary tract infection": "Urologist",
    "Psoriasis": "Dermatologist",
    "Impetigo": "Dermatologist"
}


@csrf_exempt
def user_add_diseases(request):
    if request.method == "POST":
        try:
            # 1. Parse Input
            selected_symptoms_str = request.POST.get('a', '')
            user_symptoms = [s.strip().lower().replace(" ", "_") for s in selected_symptoms_str.split(",") if s]

            # 2. Prepare Vector (Matches 132 features from training)
            input_dict = {feature: 0 for feature in MODEL_FEATURES}
            for s in user_symptoms:
                if s in input_dict:
                    input_dict[s] = 1

            input_df = pd.DataFrame([input_dict], columns=MODEL_FEATURES)

            # 3. Predict & Recommend
            predicted_disease = clf.predict(input_df)[0]
            recommended_dept = DISEASE_TO_DEPT.get(predicted_disease, "General Physician")

            # 4. Filter Doctors from Database
            doctors = list(Doctor.objects.filter(Department__iexact=recommended_dept).values(
                'Firstname', 'Lastname', 'Qualification', 'Exprience', 'Phoneno'
            ))

            return JsonResponse({
                'status': 'ok',
                'predicted_disease': predicted_disease,
                'recommended_dept': recommended_dept,
                'doctors': doctors
            })
        except Exception as e:
            return JsonResponse({'status': 'error', 'message': str(e)})

    return JsonResponse({'status': 'error', 'message': 'Invalid request method'})