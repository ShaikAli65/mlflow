kubectl port-forward -n mlops svc/mlflow-tracking 5000:8080 &
kubectl port-forward -n observability svc/monitoring-kube-prometheus-prometheus 9090:9090 &
kubectl port-forward -n observability svc/monitoring-grafana 3000:80 &
