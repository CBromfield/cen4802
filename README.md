# CEN4802 – Study Spot Finder

# 

# Author: Christopher Bromfield

# 

# Description

# 

Study Spot Finder is a Java web application that displays study locations and their quietness ratings. Users can view available study locations and filter for quiet study spots.

# 

# Final Project Overview

# 

This project demonstrates an integrated DevOps workflow that automates application building, testing, packaging, containerization, deployment, and performance testing.

# 

# Technologies Used

# 

Git and GitHub – Version control



Java 21 and Spring Boot – Application development



Maven – Build automation



JUnit – Unit testing



Jenkins – Continuous integration



Docker – Containerization



Kubernetes – Scaling and load balancing



Terraform – Infrastructure as Code



SLF4J and Logback – Application logging



Docker Stats – Systems monitoring



VisualVM – Software profiling



PowerShell – Automated load testing



Integrated DevOps Pipeline

# 

# The Jenkins pipeline performs the following stages:

# 

Checkout source code from GitHub.



Compile the Java application.



Execute JUnit unit tests.



Package the application into a JAR file.



Build the Docker container image.



Provision and deploy the application using Terraform.



Execute automated load testing and archive the results.

# 

# Environment Requirements

# 

Windows 11



Java 21



Maven 3.9.16



Jenkins



Docker Desktop with Kubernetes enabled



Terraform



VisualVM



PowerShell

# 

#### The Jenkinsfile contains workstation-specific executable paths. These paths must be adjusted when reproducing the project on another computer.

#### 

#### Running the Application Locally

# 

# Clone the repository:

# 

#### git clone https://github.com/CBromfield/cen4802.git

#### cd cen4802

# 

# Build and test the application:

# 

mvn clean package



Start the application:



mvn spring-boot:run

# 

# Jenkins Configuration

# 

Create a Jenkins Pipeline job using Pipeline script from SCM.

# 

#### Repository: https://github.com/CBromfield/cen4802.git

# 

# Branch: \*/main

# 

# Script path: Jenkinsfile

# 

# Maven tool name: Maven 3.9.16

# 

#### Select Build Now to execute the complete pipeline.

# 

# The Terraform-deployed application is available at:

# 

#### http://localhost:8086

#### 

#### Terraform state is maintained in the Jenkins workspace and should be preserved between builds.

# 

Advanced Enhancement 1: Kubernetes Scaling and Load Balancing



Kubernetes provides horizontal scaling and distributes application traffic across multiple replicas.



The application image is built by Jenkins. For the Docker Desktop kind-based Kubernetes environment, import the image into the Kubernetes node:



docker save -o study-spot-final.tar study-spot-finder:final

cmd /c "docker exec -i desktop-control-plane ctr -n k8s.io images import - < study-spot-final.tar"



Deploy the application:



kubectl apply -f kubernetes.yaml

kubectl rollout restart deployment study-spot-finder

kubectl rollout status deployment study-spot-finder



Scale the deployment:



kubectl scale deployment study-spot-finder --replicas=3

kubectl rollout status deployment study-spot-finder

kubectl get pods -o wide

kubectl get services

kubectl get endpointslices



Generate traffic through the Kubernetes service:



kubectl run load-generator --image=busybox:1.36 --restart=Never -- sh -c 'for i in $(seq 1 100); do wget -q -O /dev/null http://study-spot-service:8080/ \&\& echo Request-$i-success; done'



Review the results:



kubectl logs load-generator

kubectl logs -l app=study-spot-finder --prefix=true --tail=10

kubectl delete pod load-generator



Testing successfully completed 100 requests, with application logs confirming that all three replicas received traffic.



Advanced Enhancement 2: Automated Load Testing



A PowerShell load testing script is integrated into the Jenkins pipeline.



powershell -NoProfile -ExecutionPolicy Bypass -File .\\scripts\\load-test.ps1 -Url http://localhost:8086 -Requests 100 -Workers 4



The script measures:



Successful requests



Failed requests



Average response time



95th percentile response time



Total execution time



Results are exported to a CSV file and archived by Jenkins. Failed HTTP requests cause the load testing stage to fail.



The integrated Jenkins pipeline successfully completed 100 requests with zero failures.



Application Logging



SLF4J and Logback provide application logging for monitoring activity and troubleshooting application behavior.



Container logs can be viewed using:



docker logs study-spot-terraform



Systems Monitoring



Docker Stats provides real-time container resource measurements.



docker stats study-spot-terraform



Additional testing was performed using three workloads of 2,000 requests with eight concurrent workers.



All 6,000 requests completed successfully with zero failures.



CPU usage increased during testing and returned to near-idle levels afterward.



Software Profiling



VisualVM was used to examine CPU activity, heap memory, loaded classes, threads, and Java object memory usage.



The Jenkins-generated JAR was launched as a separate JVM on port 8084 for profiling.



java "-Dcom.sun.management.jmxremote" -jar target/study-spot-finder-0.0.1-SNAPSHOT.jar --server.port=8084



Memory sampling identified byte arrays as the largest sampled object category, representing approximately 21.1% of sampled memory.



Potential future improvements include investigating repeated object creation and reusing application data where appropriate.



Infrastructure as Code



Terraform defines the Docker network and application container through configuration files located in the terraform directory.



Jenkins automatically initializes, validates, plans, and applies the Terraform configuration.



Project Limitations and Future Improvements



Replace workstation-specific executable paths with portable configurations.



Replace the fixed deployment wait with an automated readiness check.



Add configurable response-time thresholds to load testing.



Automate Kubernetes image distribution and deployment.



Further investigate CPU and memory performance.



The current performance results represent local development testing rather than production benchmarks.


Jenkins SCM polling is configured to check for repository changes approximately every five minutes.

Jenkins SCM polling is configured to check for repository changes approximately every five minutes.
