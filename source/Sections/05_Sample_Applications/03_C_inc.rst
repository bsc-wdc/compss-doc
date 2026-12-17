.. _c_sample_applications:

|:mage:| C/C++
##############

New to C COMPSs? The :ref:`COMPSs C in a Nutshell
<Sections/02_App_Development/03_C/00_COMPSs_C_Nutshell:COMPSs C in a Nutshell>`
page summarizes the programming model, and the
:ref:`app_development_c` section holds the full reference for the task
definition interface, parameter types and directions, and application
compilation and execution.

The first two examples in this section are simple applications developed
in COMPSs to easily illustrate how to code, compile and run COMPSs
applications. These applications are executed locally and show different
ways to take advantage of all the COMPSs features.

The rest of the examples are more elaborated and consider the execution
in a cloud platform where the VMs mount a common storage on
**/sharedDisk** directory. This is useful in the case of applications
that require working with big files, allowing to transfer data only
once, at the beginning of the execution, and to enable the application
to access the data directly during the rest of the execution.


.. nbgallery::
    :name: c_sample_apps

    05_Sample_Applications/03_C/Simple
    05_Sample_Applications/03_C/Increment