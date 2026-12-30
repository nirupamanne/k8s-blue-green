# Kubernetes Blue-Green Deployment

## 1. Introduction

Blue-Green Deployment is a deployment strategy where we maintain two environments: Blue and Green.

- **Blue:** Current application version.
- **Green:** New application version.

We use Kubernetes Services to switch traffic between these environments.

**Main purpose:** Deploy a new application version without disturbing the existing application and perform an easy rollback if something goes wrong.

## 2. Architecture

| Component | Purpose |
|---|---|
| Blue Deployment | Runs the current application |
| Green Deployment | Runs the new application |
| Main Service | Handles production traffic |
| Preview Service | Tests the new application |
| Debug Pod | Used for testing connectivity |

Initial configuration:
- Blue Deployment: 4 replicas
- Green Deployment: 4 replicas
- Main Service → Blue
- Preview Service → Green

## 3. Project Structure

```text
k8s-blue-green/
│
├── Dockerfile
├── 01-blue-d.yaml
├── 02-main-s.yaml
├── debug.yaml
├── 03-green-d.yaml
└── 04-preview-s.yaml
```

## 4. Initial Setup

### Step 1: Build Docker image

```bash
docker build -t joindevops/blue-green:1.0.0 .
```

### Step 2: Push image to Docker Hub

```bash
docker push joindevops/blue-green:1.0.0
```

### Step 3: Create Blue Deployment

```bash
kubectl apply -f 01-blue-d.yaml
```

### Step 4: Create Main Service

```bash
kubectl apply -f 02-main-s.yaml
```

### Step 5: Create Debug Pod

```bash
kubectl apply -f debug.yaml
```

Check resources:

```bash
kubectl get pods
kubectl get deployments
kubectl get svc
```

Test the application:

```bash
kubectl exec -it debug -- bash
curl http://nginx
```

**Expected output:**

```text
1.0.0
```

Now Blue is serving production traffic.

## 5. Deploy New Version in Green

Suppose developers release a new application version `1.1.0`.

### Step 1: Build and push new image

```bash
docker build -t joindevops/blue-green:1.1.0 .
docker push joindevops/blue-green:1.1.0
```

### Step 2: Update Green Deployment

Open `03-green-d.yaml` and update the image:

```yaml
image: joindevops/blue-green:1.1.0
```

Apply:

```bash
kubectl apply -f 03-green-d.yaml
```

### Step 3: Configure Preview Service

In `04-preview-s.yaml`, make sure the selector points to Green:

```yaml
selector:
  version: green
```

Apply:

```bash
kubectl apply -f 04-preview-s.yaml
```

### Step 4: Test new version

```bash
kubectl exec -it debug -- bash
curl http://nginx-preview
```

**Expected output:**

```text
1.1.0
```

Now we have verified that the new Green version is working.

### Step 5: Switch production traffic to Green

```bash
kubectl patch service nginx -p '{"spec":{"selector":{"version":"green"}}}'
```

Test:

```bash
curl http://nginx
```

**Expected output:**

```text
1.1.0
```

Now Green is serving production traffic.

## 6. Deploy Another New Version in Blue

Suppose developers release version `1.2.0`.

### Step 1: Build and push image

```bash
docker build -t joindevops/blue-green:1.2.0 .
docker push joindevops/blue-green:1.2.0
```

### Step 2: Update Blue Deployment

Open `01-blue-d.yaml` and update:

```yaml
image: joindevops/blue-green:1.2.0
```

Apply:

```bash
kubectl apply -f 01-blue-d.yaml
```

### Step 3: Update Preview Service

Change the Preview Service selector to Blue:

```yaml
selector:
  version: blue
```

Apply:

```bash
kubectl apply -f 04-preview-s.yaml
```

### Step 4: Health check

```bash
curl http://nginx-preview
```

Expected output:

```text
1.2.0
```

### Step 5: Switch production traffic to Blue

```bash
kubectl patch service nginx -p '{"spec":{"selector":{"version":"blue"}}}'
```

Test:

```bash
curl http://nginx
```

Expected output:

```text
1.2.0
```

Now Blue is serving production traffic.

## 7. Rollback Scenario

**What is rollback?**

Rollback means going back to the previous stable application version when the latest version has an issue.

Example:

- Current Blue version: `1.2.0`
- Previous Green version: `1.1.0`

Suppose version `1.2.0` has a problem.

### Step 1: Start previous Green Deployment

```bash
kubectl scale deployment nginx-green --replicas=4
```

### Step 2: Check Pods

```bash
kubectl get pods
```

Make sure Green Pods are Ready.

### Step 3: Switch traffic back to Green

```bash
kubectl patch service nginx -p '{"spec":{"selector":{"version":"green"}}}'
```

### Step 4: Verify application

```bash
curl http://nginx
```

Expected output:

```text
1.1.0
```

Now production traffic is going to the previous stable version.

**Rollback completed!**

## 8. Important Commands

| Command | Purpose |
|---|---|
| `docker build` | Build Docker image |
| `docker push` | Push image to Docker Hub |
| `kubectl apply -f` | Apply YAML configuration |
| `kubectl get pods` | Check Pods |
| `kubectl get deployments` | Check Deployments |
| `kubectl get svc` | Check Services |
| `kubectl patch service` | Switch application traffic |
| `kubectl scale` | Increase or decrease replicas |
| `kubectl describe pod` | Check Pod details |
| `kubectl exec` | Execute commands inside a Pod |
| `curl` | Test application response |

## 9. Real-Time Scenario

Imagine an e-commerce application running in production.

The current application version is `1.1.0`.

Developers release a new version `1.2.0` with some new features.

**How will we deploy it?**

1. Keep the existing application running.
2. Deploy version `1.2.0` in the Blue environment.
3. Test the new version using the Preview Service.
4. Perform health checks.
5. If everything works, switch the Main Service to Blue.
6. If the new version has an issue, switch traffic back to Green.

This helps avoid unnecessary downtime and makes rollback easier.


**GitHub Repository:** https://github.com/nirupamanne/k8s-blue-green
