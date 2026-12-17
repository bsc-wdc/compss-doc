.. _java_sample_applications:

|:coffee:| Java
###############

New to Java COMPSs? The :ref:`COMPSs Java in a Nutshell
<Sections/02_App_Development/01_Java/00_COMPSs_Java_Nutshell:COMPSs Java in a Nutshell>`
page summarizes the programming model, and the
:ref:`app_development_java` section holds the full reference for the
task-definition interface, parameter types and directions, and application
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
    :name: java_sample_apps

    05_Sample_Applications/01_Java/Hello_world.rst
    05_Sample_Applications/01_Java/Simple.rst
    05_Sample_Applications/01_Java/Increment.rst
    05_Sample_Applications/01_Java/Matmul.rst
    05_Sample_Applications/01_Java/SparseLU.rst
    05_Sample_Applications/01_Java/Blast.rst