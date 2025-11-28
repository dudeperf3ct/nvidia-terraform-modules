variable "existing_vpc_details" {
  type = object({
    vpc_id     = string
    subnet_ids = list(string)
  })
  description = "Existing VPC details. Required."

  validation {
    condition     = var.existing_vpc_details != null && var.existing_vpc_details.vpc_id != "" && length(var.existing_vpc_details.subnet_ids) > 0
    error_message = "existing_vpc_details must include a vpc_id and at least one subnet_id."
  }
}

variable "additional_security_group_ids" {
  type        = list(string)
  default     = []
  description = "Additional security groups to attach to node groups."
}

variable "additional_node_security_groups_rules" {
  type        = map(any)
  default     = {}
  description = "Additional security group rules to merge into the node security group."
}

variable "ssh_key" {
  type        = string
  default     = ""
  description = "SSH key name to attach to nodes."
}

variable "cluster_name" {
  type        = string
  default     = "eks-cluster-tf"
  description = "Name for the EKS Cluster"
}

variable "cluster_version" {
  type        = string
  default     = "1.30"
  description = "Version of EKS to install on the control plane (Major and Minor version only, do not include the patch)"
}

/************************
  GPU-only  Node Pool Variables
*************************/

variable "gpu_ami_id" {
  type        = string
  default     = ""
  description = "AMI ID of the EKS Ubuntu Image corresponding to the region and version of the cluster. Not required as we do a lookup for this image"
}

variable "gpu_instance_type" {
  type        = string
  default     = "g4dn.2xlarge"
  description = "GPU EC2 worker node instance type"
}

variable "max_gpu_nodes" {
  type        = number
  default     = 5
  description = "Maximum number of GPU nodes in the Autoscaling Group"
}

variable "min_gpu_nodes" {
  type        = number
  default     = 2
  description = "Minimum number of GPU nodes in the Autoscaling Group"
}

variable "desired_count_gpu_nodes" {
  type        = number
  default     = 2
  description = "Desired number of GPU nodes in the Autoscaling Group"
}

variable "gpu_node_pool_root_disk_size_gb" {
  type        = number
  default     = 512
  description = "The size of the root disk on all GPU nodes in the EKS-managed GPU-only Node Pool."
}

variable "gpu_node_pool_root_volume_type" {
  type        = string
  default     = "gp2"
  description = "The type of disk to use for the GPU node pool root disk (eg. gp2, gp3). Note, this is different from the type of disk used by applications via EKS Storage classes/PVs & PVCs"
}

variable "gpu_node_pool_delete_on_termination" {
  type        = bool
  default     = true
  description = "Delete the VM nodes root filesystem on each node of the instance type. This is set to true by default, but can be changed when desired when using the 'local-storage provisioner' and are keeping important application data on the nodes"
}

variable "gpu_node_pool_additional_user_data" {
  type        = string
  default     = ""
  description = "User data that is appended to the user data script after of the EKS bootstrap script on EKS-managed GPU node pool."
}

/************************
  CPU-only  Node Pool Variables
*************************/

variable "cpu_instance_type" {
  type        = string
  default     = "t2.xlarge"
  description = "CPU EC2 worker node instance type"
}

variable "cpu_node_pool_root_disk_size_gb" {
  type        = number
  default     = 512
  description = "The size of the root disk on all GPU nodes in the EKS-managed GPU-only Node Pool. This is primarily for container image storage on the node"
}

variable "cpu_node_pool_root_volume_type" {
  type        = string
  default     = "gp2"
  description = "The type of disk to use for the GPU node pool root disk (eg. gp2, gp3). Note, this is different from the type of disk used by applications via EKS Storage classes/PVs & PVCs"
}

variable "cpu_node_pool_delete_on_termination" {
  type        = bool
  default     = true
  description = "Delete the VM nodes root filesystem on each node of the instance type. This is set to true by default, but can be changed when desired when using the 'local-storage provisioner' and are keeping important application data on the nodes"
}

variable "cpu_node_pool_additional_user_data" {
  type        = string
  default     = ""
  description = "User data that is appended to the user data script after of the EKS bootstrap script on EKS-managed GPU node pool."
}

variable "max_cpu_nodes" {
  type        = number
  default     = 2
  description = "Maximum number of CPU nodes in the Autoscaling Group"
}

variable "min_cpu_nodes" {
  type        = number
  default     = 0
  description = "Minimum number of CPU nodes in the Autoscaling Group"
}

variable "desired_count_cpu_nodes" {
  type        = number
  default     = 1
  description = "Desired number of CPU nodes in the Autoscaling Group"
}


/************************
  GPU Operator Variables
*************************/

variable "install_gpu_operator" {
  default     = true
  type        = boolean
  description = "Whether to Install GPU Operator. Defaults to false available."
}

variable "gpu_operator_version" {
  default     = "v25.3.0"
  description = "Version of the GPU Operator to deploy. Defaults to latest available. "
}

variable "gpu_operator_driver_version" {
  type        = string
  default     = "570.124.06"
  description = "The NVIDIA Driver version deployed with GPU Operator. Defaults to latest available."
}

variable "gpu_operator_namespace" {
  type        = string
  default     = "gpu-operator"
  description = "The namespace for the GPU operator deployment"
}

variable "install_nim_operator" {
  default     = false
  type        = boolean
  description = "Whether to Install NIM Operator. Defaults to false available."
}

variable "nim_operator_version" {
  default     = "v1.0.1"
  description = "Version of the GPU Operator to deploy. Defaults to latest available."
}

variable "nim_operator_namespace" {
  type        = string
  default     = "nim-operator"
  description = "The namespace for the GPU operator deployment"
}
