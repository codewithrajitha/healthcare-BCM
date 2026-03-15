from django.contrib.auth.models import User
from django.db import models

# Create your models here.


class Patient(models.Model):
    LOGIN=models.ForeignKey(User,on_delete=models.CASCADE)
    Firstname=models.CharField(max_length=25)
    Lastname=models.CharField(max_length=25)
    Gender=models.CharField(max_length=10)
    Phoneno=models.BigIntegerField()
    Dob=models.DateField()
    Email=models.CharField(max_length=50)
    photo = models.FileField()
    latitude=models.CharField(max_length=10)
    longitude=models.CharField(max_length=10)

class Hospital(models.Model):
    LOGIN=models.ForeignKey(User,on_delete=models.CASCADE)
    name=models.CharField(max_length=25)
    latitude=models.CharField(max_length=10)
    longitude=models.CharField(max_length=10)
    place=models.CharField(max_length=10)
    Phoneno=models.BigIntegerField()
    Email=models.CharField(max_length=50)
    photo = models.FileField()


class Doctor(models.Model):
    LOGIN=models.ForeignKey(User,on_delete=models.CASCADE)
    Firstname = models.CharField(max_length=25)
    Lastname = models.CharField(max_length=25)
    place = models.CharField(max_length=25)
    Department = models.CharField(max_length=100)
    Qualification = models.CharField(max_length=100)
    Exprience = models.CharField(max_length=50)
    Email = models.CharField(max_length=50)
    Phoneno = models.BigIntegerField()
    Gender = models.CharField(max_length=10)
    Dob = models.DateField()
    idproof=models.FileField()
    photo=models.FileField()


class Schedule(models.Model):
    Date = models.DateField()
    Doctor= models.ForeignKey(Doctor, on_delete=models.CASCADE)
    Fromtime=models.TimeField()
    Totime = models.TimeField()
    Status = models.CharField(max_length=20)

class Booking(models.Model):
    Schedule = models.ForeignKey(Schedule, on_delete=models.CASCADE)
    Patient=models.ForeignKey(Patient, on_delete=models.CASCADE)
    Status=models.CharField(max_length=20)
    Date = models.DateField()

class Prescriptionn(models.Model):
    BookingDoctor=models.ForeignKey(Booking, on_delete=models.CASCADE)
    Prescription=models.CharField(max_length=100)
    Report = models.CharField(max_length=100)
    Date=models.DateField()



class Doctor_fedback(models.Model):
    Patient= models.ForeignKey(Patient, on_delete=models.CASCADE)
    Doctor= models.ForeignKey(Doctor, on_delete=models.CASCADE)
    Feedbacks= models.CharField(max_length=100)
    Date=models.CharField(max_length=40)
    Rating=models.FloatField()



class Complaint(models.Model):
    Patient= models.ForeignKey(Patient, on_delete=models.CASCADE)
    Complaints=models.CharField(max_length=1000)
    Reply=models.CharField(max_length=1000)
    Date = models.DateField()


class Notification(models.Model):
    Notifications=models.CharField(max_length=1000)
    Date = models.CharField(max_length=30)

